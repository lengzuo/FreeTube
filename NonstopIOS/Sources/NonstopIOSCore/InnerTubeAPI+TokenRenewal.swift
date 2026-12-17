import Foundation
import os

private let tubeLog = Logger(subsystem: appSubsystem, category: "InnerTube")

extension InnerTubeAPI {

    func dataRenewingRejectedToken(for request: URLRequest, token: String?) async throws -> (Data, URLResponse) {
        let rejected = try await session.data(for: request)
        guard let token, (rejected.1 as? HTTPURLResponse)?.statusCode == 401,
            let renewed = await tokenRenewal.renewedToken(replacing: token), renewed != token
        else { return rejected }
        tubeLog.notice("HTTP 401 for a Bearer token — sending again with a renewed token")
        if authToken == token { authToken = renewed }
        var retry = request
        retry.setValue("Bearer \(renewed)", forHTTPHeaderField: "Authorization")
        return try await session.data(for: retry)
    }
}
