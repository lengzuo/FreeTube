import Foundation

public actor AccessTokenRenewal {

    public typealias Handler = @Sendable (_ rejectedToken: String) async -> String?

    public static let shared = AccessTokenRenewal()

    private var handler: Handler?

    public init() {}

    public func setHandler(_ handler: Handler?) {
        self.handler = handler
    }

    func renewedToken(replacing rejectedToken: String) async -> String? {
        await handler?(rejectedToken)
    }
}
