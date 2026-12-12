import AVFoundation
import SmartTubeIOSCore

private let playerLog = CrashlyticsLogger(category: "Player")

/// Why the AVPlayer path could not start a video.
public enum AVPlayerLoadFailure: Equatable, Sendable {
    case noPlayableStream
    case noAudioStream
}

extension PlaybackViewModel {

    var hasReadyItem: Bool { player.currentItem?.status == .readyToPlay }

    func reportLoadFailureIfNothingPlayed() {
        guard !hasReadyItem, let video = currentVideo else { return }
        reportLoadFailure(.noPlayableStream, for: video)
    }

    func reportLoadFailure(_ failure: AVPlayerLoadFailure, for video: Video) {
        guard let onLoadFailure else { return }
        playerLog.notice("[loadFailure] \(String(describing: failure)) for \(video.id) — handing back to router")
        onLoadFailure(video, failure)
    }
}
