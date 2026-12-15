#if os(iOS) && !targetEnvironment(macCatalyst)
import AuthenticationServices
import UIKit

@MainActor
final class ActivationBrowserSession: NSObject, ASWebAuthenticationPresentationContextProviding {

    private var session: ASWebAuthenticationSession?

    func open(_ url: URL) {
        close()
        let session = ASWebAuthenticationSession(
            url: url,
            callbackURLScheme: nil,
            completionHandler: Self.ignoreCompletion
        )
        session.presentationContextProvider = self
        session.prefersEphemeralWebBrowserSession = false
        self.session = session
        if !session.start() {
            authLog.error("Activation browser session did not start")
            self.session = nil
        }
    }

    func close() {
        session?.cancel()
        session = nil
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let activeScene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        return activeScene?.keyWindow ?? ASPresentationAnchor()
    }

    // The system can call the completion handler off the main thread, so it must not be main-actor isolated.
    nonisolated private static let ignoreCompletion: @Sendable (URL?, Error?) -> Void = { _, _ in }
}
#endif
