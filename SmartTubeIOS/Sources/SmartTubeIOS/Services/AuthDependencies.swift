import Foundation
import SmartTubeIOSCore

struct AuthDependencies: Sendable {
    var send: @Sendable (URLRequest) async throws -> (Data, URLResponse)
    var credentials: @Sendable () async -> YouTubeClientCredentials
    var sleep: @Sendable (TimeInterval) async throws -> Void

    static func live() -> AuthDependencies {
        let fetcher = YouTubeClientCredentialsFetcher()
        return AuthDependencies(
            send: { try await URLSession.shared.data(for: $0) },
            credentials: { await fetcher.credentials() },
            sleep: { try await Task.sleep(for: .seconds($0)) }
        )
    }
}
