#if os(iOS)
import Foundation
import OSLog
import SmartTubeIOSCore

private let routerLog = Logger(subsystem: appSubsystem, category: "PlayerRouter")

// MARK: - PlayerRouter
//
// Single "open this video" decision point for iOS. Every place that lets the user
// tap a video calls `open(video:api:)`, so the engine choice (`PlayerEngine.choose`)
// and the mini-player conflict rule live in one place. AVPlayer and TOS playback are
// mutually exclusive: opening one stops the other first.
//
// The engine is chosen once, when the video opens (ADR-0010). When AVPlayer cannot
// resolve any playable stream before playback starts, the router reopens the same
// video in TOS. That is a load-time choice, not the mid-playback handoff ADR-0007
// forbids.
@MainActor
@Observable
public final class PlayerRouter {
    private let playerState: PlayerStateStore
    private let tosState: TOSPlayerStateStore
    private let settingsStore: SettingsStore
    private var lastAPI: InnerTubeAPI?
    /// The video that AVPlayer could not start; the next open of it goes to TOS.
    public private(set) var avPlayerFallbackVideoId: String?

    public init(playerState: PlayerStateStore, tosState: TOSPlayerStateStore, settingsStore: SettingsStore) {
        self.playerState = playerState
        self.tosState = tosState
        self.settingsStore = settingsStore
        playerState.vm.onLoadFailure = { [weak self] video, failure in
            Task { @MainActor [weak self] in self?.reopenInTOS(video: video, after: failure) }
        }
    }

    /// `incognito` (#94) skips recording this video to watch history / resume
    /// position — currently only honored by the TOS pipeline.
    public func open(video: Video, api: InnerTubeAPI, incognito: Bool = false, startTime: TimeInterval? = nil) {
        lastAPI = api
        if avPlayerFallbackVideoId != video.id { avPlayerFallbackVideoId = nil }
        let engine = PlayerEngine.choose(engineInputs(for: video))
        routerLog.notice(
            "[router] open id=\(video.id, privacy: .public) engine=\(String(describing: engine), privacy: .public)")
        switch engine {
        case .tos:
            if playerState.presentation != .hidden { playerState.stop() }
            tosState.play(video: video, api: api, incognito: incognito)
        case .avPlayer:
            if tosState.presentation != .hidden { tosState.stop() }
            playerState.vm.updateSettings(settingsStore.settings)
            playerState.play(video: video, startTime: startTime)
        }
    }

    /// Turns audio-only on and reopens the TOS player's current video, which then
    /// plays on AVPlayer from the current TOS position.
    func reopenCurrentTOSVideoAsAudioOnly(api: InnerTubeAPI) {
        guard let video = tosState.currentVideo else { return }
        let position = tosState.vm?.currentTime
        tosState.vm?.saveProgress()
        settingsStore.settings.audioOnlyMode = true
        open(video: video, api: api, startTime: position)
    }

    func engineInputs(for video: Video) -> PlayerEngine.Inputs {
        PlayerEngine.Inputs(
            useTOSPlayerOnIOS: settingsStore.useTOSPlayerOnIOS,
            backgroundPlaybackEnabled: settingsStore.settings.backgroundPlaybackEnabled,
            audioOnlyMode: settingsStore.settings.audioOnlyMode,
            isTOSFallbackVideo: tosState.fallbackVideoId == video.id,
            isAVPlayerFallbackVideo: avPlayerFallbackVideoId == video.id
        )
    }

    private func reopenInTOS(video: Video, after failure: AVPlayerLoadFailure) {
        guard let api = lastAPI, settingsStore.useTOSPlayerOnIOS, avPlayerFallbackVideoId != video.id else { return }
        routerLog.notice(
            "[router] AVPlayer could not resolve \(String(describing: failure), privacy: .public) for \(video.id, privacy: .public) — reopening in TOS"
        )
        avPlayerFallbackVideoId = video.id
        open(video: video, api: api)
        if failure == .noAudioStream {
            tosState.vm?.noticeMessage = String(
                localized: "Audio only is not available for this video", bundle: .module)
        }
    }
}
#endif  // os(iOS)
