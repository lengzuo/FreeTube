import AVFoundation
import SmartTubeIOSCore

private let playerLog = CrashlyticsLogger(category: "Player")

/// Why the AVPlayer path could not start a video.
public enum AVPlayerLoadFailure: Equatable, Sendable {
    case noPlayableStream
    case startTimedOut
}

extension PlaybackViewModel {

    /// Records that the current load produced a ready item. From then on no failure of
    /// this load hands the video to TOS (ADR-0007).
    func markItemReady() {
        guard !didBecomeReady else { return }
        didBecomeReady = true
    }

    func reportLoadFailureIfNothingPlayed() {
        guard !didBecomeReady, let video = currentVideo, let onLoadFailure else { return }
        playerLog.notice("[loadFailure] noPlayableStream for \(video.id) — handing back to router")
        onLoadFailure(video, .noPlayableStream)
    }
}
