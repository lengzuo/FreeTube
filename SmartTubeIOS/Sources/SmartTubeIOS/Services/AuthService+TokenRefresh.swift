import Foundation
import SmartTubeIOSCore

enum AuthTuning {
    static let refreshLeadTime: TimeInterval = 5 * 60
    static let refreshRetryDelay: TimeInterval = 60
}

extension AuthService {

    // MARK: - Token refresh

    /// Refreshes the access token. Callers that arrive during a refresh share its result.
    func refreshedAccessToken() async throws -> String {
        if let refreshInFlight { return try await refreshInFlight.value }
        guard let refresh = refreshToken else { throw AuthError.notSignedIn }
        let generation = sessionGeneration
        let task = Task {
            defer { if sessionGeneration == generation { refreshInFlight = nil } }
            let creds = await dependencies.credentials()
            return try await retryWithBackoff(maxAttempts: 2) {
                try await self.refreshAccessToken(refreshToken: refresh, creds: creds, generation: generation)
            }
        }
        refreshInFlight = task
        return try await task.value
    }

    func renewedAccessToken(replacing rejectedToken: String) async -> String? {
        if let current = accessToken, current != rejectedToken { return current }
        return try? await refreshedAccessToken()
    }

    private func refreshAccessToken(
        refreshToken: String, creds: YouTubeClientCredentials, generation: Int
    ) async throws -> String {
        var req = URLRequest(url: Self.tokenURL)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.httpBody = formEncode([
            "refresh_token": refreshToken,
            "client_id": creds.clientId,
            "client_secret": creds.clientSecret,
            "grant_type": "refresh_token",
        ])

        let (data, response) = try await dependencies.send(req)
        guard sessionGeneration == generation else { throw CancellationError() }
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0

        // Detect permanent refresh-token failures (revoked, expired, invalid credentials).
        // Google returns HTTP 400/401 with {"error":"invalid_grant"} or "invalid_client".
        // These are unrecoverable — sign out so the user isn't stuck with stale tokens.
        if (statusCode == 400 || statusCode == 401),
            let errJson = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let oauthError = errJson["error"] as? String,
            ["invalid_grant", "invalid_client", "unauthorized_client"].contains(oauthError)
        {
            authLog.error("refreshAccessToken: permanent failure (\(oauthError)) — signing out")
            signOut()
            throw AuthError.tokenExchangeFailed
        }

        guard (200..<300).contains(statusCode),
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let token = json["access_token"] as? String
        else { throw AuthError.tokenExchangeFailed }

        accessToken = token
        if let rotated = json["refresh_token"] as? String { self.refreshToken = rotated }
        if let exp = json["expires_in"] as? TimeInterval {
            tokenExpiry = Date().addingTimeInterval(exp - 60)
        }
        isSignedIn = true
        saveToKeychain()
        scheduleProactiveRefresh()
        return token
    }
}
