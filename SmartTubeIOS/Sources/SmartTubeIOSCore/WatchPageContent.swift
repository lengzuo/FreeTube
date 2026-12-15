import Foundation

public struct WatchPageContent: Equatable, Sendable {
    public let queue: [Video]
    public let related: [Video]

    public static let empty = WatchPageContent(queue: [], related: [])

    public init(queue: [Video], related: [Video]) {
        self.queue = queue
        self.related = related
    }

    public static func make(currentVideoId: String, upcomingQueue: [Video], related: [Video]) -> WatchPageContent {
        var listedIds: Set<String> = [currentVideoId]
        let queue = upcomingQueue.filter { listedIds.insert($0.id).inserted }
        let relatedOnly = related.filter { !$0.isShort && listedIds.insert($0.id).inserted }
        return WatchPageContent(queue: queue, related: relatedOnly)
    }
}

extension CurrentQueueStore {
    public func upcomingVideos(after video: Video) -> [Video] {
        guard video.playlistId == Self.playlistID, let index = video.playlistIndex else { return [] }
        return remainingVideos(after: index)
    }
}
