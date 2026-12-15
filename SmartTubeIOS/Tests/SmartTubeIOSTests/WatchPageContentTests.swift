import Foundation
import Testing

@testable import SmartTubeIOSCore

@Suite("Watch page list content")
struct WatchPageContentTests {

    private func video(_ id: String, isShort: Bool = false) -> Video {
        var video = Video(id: id, title: id, channelTitle: "Channel")
        video.isShort = isShort
        return video
    }

    @Test("The queue comes first and keeps its order")
    func queueKeepsOrder() {
        let content = WatchPageContent.make(
            currentVideoId: "now", upcomingQueue: [video("q1"), video("q2")], related: [video("r1")])
        #expect(content.queue.map(\.id) == ["q1", "q2"])
        #expect(content.related.map(\.id) == ["r1"])
    }

    @Test("The current video is in no section")
    func currentVideoIsExcluded() {
        let content = WatchPageContent.make(
            currentVideoId: "now", upcomingQueue: [video("now"), video("q1")], related: [video("now"), video("r1")])
        #expect(content.queue.map(\.id) == ["q1"])
        #expect(content.related.map(\.id) == ["r1"])
    }

    @Test("A video in the queue does not show again in the related section")
    func queuedVideoIsNotRelated() {
        let content = WatchPageContent.make(
            currentVideoId: "now", upcomingQueue: [video("q1")], related: [video("q1"), video("r1"), video("r1")])
        #expect(content.related.map(\.id) == ["r1"])
    }

    @Test("Shorts are not in the related section")
    func shortsAreExcluded() {
        let content = WatchPageContent.make(
            currentVideoId: "now", upcomingQueue: [], related: [video("s1", isShort: true), video("r1")])
        #expect(content.related.map(\.id) == ["r1"])
    }
}
