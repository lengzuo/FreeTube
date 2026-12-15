import Foundation
import Testing

@testable import SmartTubeIOS
@testable import SmartTubeIOSCore

private actor TokenEndpointStub {
    private var queuedReplies: [(status: Int, body: Data)] = []
    private var requestBodies: [String] = []
    private var isHolding = false
    private var held: [CheckedContinuation<Void, Never>] = []

    var requestCount: Int { requestBodies.count }

    var refreshTokensSent: [String] {
        requestBodies
            .filter { $0.contains("grant_type=refresh_token") }
            .compactMap { body in
                body.split(separator: "&")
                    .first { $0.hasPrefix("refresh_token=") }
                    .map { String($0.dropFirst("refresh_token=".count)) }
            }
    }

    func enqueue(status: Int, body: Data) {
        queuedReplies.append((status, body))
    }

    func hold() { isHolding = true }

    func release() {
        isHolding = false
        held.forEach { $0.resume() }
        held = []
    }

    func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        requestBodies.append(request.httpBody.flatMap { String(data: $0, encoding: .utf8) } ?? "")
        if isHolding {
            await withCheckedContinuation { held.append($0) }
        }
        guard !queuedReplies.isEmpty, let url = request.url,
            let response = HTTPURLResponse(
                url: url, statusCode: queuedReplies[0].status, httpVersion: nil, headerFields: nil)
        else { throw URLError(.badServerResponse) }
        return (queuedReplies.removeFirst().body, response)
    }
}

private actor ManualSleeper {
    private(set) var requestedDelays: [TimeInterval] = []
    private var sleeping: [UUID: CheckedContinuation<Void, Never>] = [:]

    func sleep(_ delay: TimeInterval) async throws {
        let id = UUID()
        requestedDelays.append(delay)
        await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                if Task.isCancelled {
                    continuation.resume()
                } else {
                    sleeping[id] = continuation
                }
            }
        } onCancel: {
            Task { await self.wake(id) }
        }
        try Task.checkCancellation()
    }

    func wakeAll() {
        sleeping.values.forEach { $0.resume() }
        sleeping = [:]
    }

    private func wake(_ id: UUID) {
        sleeping.removeValue(forKey: id)?.resume()
    }
}

@MainActor
private struct SignedInAuth {
    nonisolated static let credentials = YouTubeClientCredentials(clientId: "client", clientSecret: "secret")

    let endpoint = TokenEndpointStub()
    let sleeper = ManualSleeper()
    let service: AuthService

    init() {
        let endpoint = endpoint
        let sleeper = sleeper
        service = AuthService(
            tokenManager: TokenManager(keychainService: "test-auth-\(UUID().uuidString)"),
            dependencies: AuthDependencies(
                send: { try await endpoint.send($0) },
                credentials: { Self.credentials },
                sleep: { try await sleeper.sleep($0) }
            )
        )
    }

    func signIn(accessTokenLifetime: Int) async throws {
        await enqueueTokens(access: "access-1", refresh: "refresh-1", lifetime: accessTokenLifetime)
        try await service.exchangeDeviceCode(deviceCode: "device", creds: Self.credentials)
    }

    func enqueueTokens(access: String, refresh: String? = nil, lifetime: Int = 3600) async {
        var json: [String: Any] = ["access_token": access, "expires_in": lifetime]
        if let refresh { json["refresh_token"] = refresh }
        await endpoint.enqueue(status: 200, body: Self.encode(json))
    }

    func enqueueServerError() async {
        await endpoint.enqueue(status: 500, body: Self.encode(["error": "internal_failure"]))
    }

    private static func encode(_ json: [String: Any]) -> Data {
        (try? JSONSerialization.data(withJSONObject: json)) ?? Data()
    }
}

@MainActor
private func until(_ condition: @MainActor () async -> Bool) async {
    while !(await condition()) {
        await Task.yield()
    }
}

@MainActor
@Suite("Auth token lifecycle", .timeLimit(.minutes(1)))
struct AuthTokenLifecycleTests {

    @Test("the scheduled refresh tries again after a failed refresh")
    func scheduledRefreshRetriesAfterFailure() async throws {
        let auth = SignedInAuth()
        try await auth.signIn(accessTokenLifetime: 3600)
        await until { await auth.sleeper.requestedDelays.count == 1 }

        await auth.enqueueServerError()
        await auth.enqueueTokens(access: "access-2")
        await auth.sleeper.wakeAll()
        await until { await auth.sleeper.requestedDelays.count == 2 }
        await auth.sleeper.wakeAll()
        await until { auth.service.accessToken == "access-2" }

        #expect(await auth.endpoint.refreshTokensSent == ["refresh-1", "refresh-1"])
    }

    @Test("a return to the foreground refreshes a token that is near expiry")
    func foregroundRefreshesTokenNearExpiry() async throws {
        let auth = SignedInAuth()
        try await auth.signIn(accessTokenLifetime: 120)
        await auth.enqueueTokens(access: "access-2")

        auth.service.handleForeground()
        await until { auth.service.accessToken == "access-2" }

        #expect(await auth.endpoint.refreshTokensSent == ["refresh-1"])
    }

    @Test("concurrent requests for a valid token share one refresh")
    func concurrentRefreshesShareOneRequest() async throws {
        let auth = SignedInAuth()
        try await auth.signIn(accessTokenLifetime: 0)
        await auth.endpoint.hold()
        await auth.enqueueTokens(access: "access-2")
        await auth.enqueueTokens(access: "access-3")

        async let first = auth.service.validAccessToken()
        async let second = auth.service.validAccessToken()
        await until { await auth.endpoint.refreshTokensSent.count >= 1 }
        for _ in 0..<100 { await Task.yield() }
        await auth.endpoint.release()
        let tokens = try await [first, second]

        #expect(tokens == ["access-2", "access-2"])
        #expect(await auth.endpoint.refreshTokensSent.count == 1)
    }

    @Test("a refresh response with a new refresh token replaces the old one")
    func refreshAdoptsRotatedRefreshToken() async throws {
        let auth = SignedInAuth()
        try await auth.signIn(accessTokenLifetime: 0)
        await auth.enqueueTokens(access: "access-2", refresh: "refresh-2", lifetime: 0)
        await auth.enqueueTokens(access: "access-3")

        _ = try await auth.service.validAccessToken()
        _ = try await auth.service.validAccessToken()

        #expect(await auth.endpoint.refreshTokensSent == ["refresh-1", "refresh-2"])
    }

    @Test("a refresh that completes after sign-out does not sign the user in again")
    func signOutDuringRefreshStaysSignedOut() async throws {
        let auth = SignedInAuth()
        try await auth.signIn(accessTokenLifetime: 0)
        await auth.endpoint.hold()
        await auth.enqueueTokens(access: "access-2")

        async let refreshed = try? auth.service.validAccessToken()
        await until { await auth.endpoint.refreshTokensSent.count == 1 }
        auth.service.signOut()
        await auth.endpoint.release()
        _ = await refreshed

        #expect(!auth.service.isSignedIn)
        #expect(auth.service.accessToken == nil)
    }

    @Test("a token that the server rejected is replaced by one refresh")
    func rejectedTokenIsRenewedOnce() async throws {
        let auth = SignedInAuth()
        try await auth.signIn(accessTokenLifetime: 3600)
        await auth.enqueueTokens(access: "access-2")

        let first = await auth.service.renewedAccessToken(replacing: "access-1")
        let second = await auth.service.renewedAccessToken(replacing: "access-1")

        #expect(first == "access-2")
        #expect(second == "access-2")
        #expect(await auth.endpoint.refreshTokensSent == ["refresh-1"])
    }
}
