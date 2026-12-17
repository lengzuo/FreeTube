import Foundation

/// The videos that AVPlayer could not start in this session. The router opens each of
/// them in TOS from then on, so a video costs the AVPlayer attempt at most once.
public struct AVPlayerFallbackMarks: Sendable {
    public struct Attempt: Sendable {
        public let videoId: String
        public let isStillOpen: Bool
        public let itemBecameReady: Bool
        public let tosAvailable: Bool

        public init(videoId: String, isStillOpen: Bool, itemBecameReady: Bool, tosAvailable: Bool) {
            self.videoId = videoId
            self.isStillOpen = isStillOpen
            self.itemBecameReady = itemBecameReady
            self.tosAvailable = tosAvailable
        }
    }

    private var videoIds: Set<String> = []

    public init() {}

    public func contains(_ videoId: String) -> Bool { videoIds.contains(videoId) }

    /// Marks the video and returns `true` when the attempt must hand over to TOS:
    /// the video is still open, no item ever became ready, TOS exists, and the video
    /// was not handed over before.
    public mutating func handOverToTOS(after attempt: Attempt) -> Bool {
        guard attempt.isStillOpen, !attempt.itemBecameReady, attempt.tosAvailable,
            !videoIds.contains(attempt.videoId)
        else { return false }
        videoIds.insert(attempt.videoId)
        return true
    }
}
