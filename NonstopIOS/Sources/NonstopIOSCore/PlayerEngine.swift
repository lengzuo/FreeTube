import Foundation

/// The playback engine that plays one video on iOS. It is chosen once, when the
/// video opens, and does not change during playback (ADR-0010).
public enum PlayerEngine: Equatable, Sendable {
    /// The WKWebView-hosted YouTube IFrame player (ADR-0006).
    case tos
    /// The native AVPlayer pipeline. It is the only engine that can play in the
    /// background and play audio without video.
    case avPlayer

    public struct Inputs: Equatable, Sendable {
        public var useTOSPlayerOnIOS: Bool
        public var backgroundPlaybackEnabled: Bool
        public var audioOnlyMode: Bool
        /// TOS hit a fatal embed error for this video.
        public var isTOSFallbackVideo: Bool
        /// AVPlayer resolved no playable stream for this video before playback started.
        public var isAVPlayerFallbackVideo: Bool

        public init(
            useTOSPlayerOnIOS: Bool,
            backgroundPlaybackEnabled: Bool,
            audioOnlyMode: Bool,
            isTOSFallbackVideo: Bool = false,
            isAVPlayerFallbackVideo: Bool = false
        ) {
            self.useTOSPlayerOnIOS = useTOSPlayerOnIOS
            self.backgroundPlaybackEnabled = backgroundPlaybackEnabled
            self.audioOnlyMode = audioOnlyMode
            self.isTOSFallbackVideo = isTOSFallbackVideo
            self.isAVPlayerFallbackVideo = isAVPlayerFallbackVideo
        }
    }

    /// The AVPlayer fallback wins over the TOS fallback, so a video that fails on
    /// both engines stays on TOS and cannot bounce between them.
    public static func choose(_ inputs: Inputs) -> PlayerEngine {
        guard inputs.useTOSPlayerOnIOS else { return .avPlayer }
        if inputs.isAVPlayerFallbackVideo { return .tos }
        if inputs.isTOSFallbackVideo { return .avPlayer }
        if inputs.audioOnlyMode || inputs.backgroundPlaybackEnabled { return .avPlayer }
        return .tos
    }
}
