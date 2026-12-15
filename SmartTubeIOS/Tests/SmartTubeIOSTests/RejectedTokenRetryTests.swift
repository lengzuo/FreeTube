import Foundation
import Testing

@testable import SmartTubeIOSCore

private final class ScriptedStatusURLProtocol: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var statuses: [Int] = []
    nonisolated(unsafe) static var authorizationHeaders: [String?] = []

    override static func canInit(with request: URLRequest) -> Bool { true }
    override static func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.authorizationHeaders.append(request.value(forHTTPHeaderField: "Authorization"))
        let status = Self.statuses.isEmpty ? 500 : Self.statuses.removeFirst()
        guard let url = request.url,
            let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: "HTTP/1.1", headerFields: nil)
        else { return }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data("{}".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

@Suite("Retry after a rejected access token", .serialized)
struct RejectedTokenRetryTests {

    private func makeAPI(statuses: [Int], renewedToken: String?) async -> InnerTubeAPI {
        ScriptedStatusURLProtocol.statuses = statuses
        ScriptedStatusURLProtocol.authorizationHeaders = []
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [ScriptedStatusURLProtocol.self]
        let renewal = AccessTokenRenewal()
        await renewal.setHandler { _ in renewedToken }
        return InnerTubeAPI(authToken: "stale", session: URLSession(configuration: config), tokenRenewal: renewal)
    }

    private func send(with api: InnerTubeAPI) async throws -> Int? {
        var request = URLRequest(url: URL(string: "https://example.invalid/youtubei/v1/browse")!)
        request.setValue("Bearer stale", forHTTPHeaderField: "Authorization")
        let (_, response) = try await api.dataRenewingRejectedToken(for: request, token: "stale")
        return (response as? HTTPURLResponse)?.statusCode
    }

    @Test("HTTP 401 is sent one more time with the renewed token")
    func retriesWithRenewedToken() async throws {
        let api = await makeAPI(statuses: [401, 200], renewedToken: "fresh")

        let status = try await send(with: api)

        #expect(status == 200)
        #expect(ScriptedStatusURLProtocol.authorizationHeaders == ["Bearer stale", "Bearer fresh"])
        #expect(await api.authToken == "fresh")
    }

    @Test("HTTP 401 is reported when no renewed token is available")
    func reportsUnauthorizedWithoutRenewedToken() async throws {
        let api = await makeAPI(statuses: [401, 200], renewedToken: nil)

        let status = try await send(with: api)

        #expect(status == 401)
        #expect(ScriptedStatusURLProtocol.authorizationHeaders == ["Bearer stale"])
    }

    @Test("HTTP 403 is not sent again")
    func doesNotRetryForbidden() async throws {
        let api = await makeAPI(statuses: [403, 200], renewedToken: "fresh")

        let status = try await send(with: api)

        #expect(status == 403)
        #expect(ScriptedStatusURLProtocol.authorizationHeaders == ["Bearer stale"])
    }
}
