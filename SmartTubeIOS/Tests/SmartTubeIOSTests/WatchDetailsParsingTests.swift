import Foundation
import Testing

@testable import SmartTubeIOSCore

@Suite("Watch details parsing")
struct WatchDetailsParsingTests {

    private let api = InnerTubeAPI()

    private static let capturedWatchNext = #"""
        {"contents": {"twoColumnWatchNextResults": {"results": {"results": {"contents": [
        {"videoPrimaryInfoRenderer": {"title": {"runs": [{"text": "Big Buck Bunny 60fps 4K - Official Blender Foundation Short Film"}]},
          "viewCount": {"videoViewCountRenderer": {"viewCount": {"simpleText": "23,693,656 views"},
            "shortViewCount": {"simpleText": "23M views"}}},
          "dateText": {"simpleText": "Nov 10, 2014"}, "relativeDateText": {"simpleText": "12 years ago"}}},
        {"videoSecondaryInfoRenderer": {"owner": {"videoOwnerRenderer": {"title": {"runs": [{"text": "Blender",
            "navigationEndpoint": {"browseEndpoint": {"browseId": "UCSMOQeBJ2RAnuFungnQOxLg", "canonicalBaseUrl": "/@BlenderOfficial"}}}]},
            "subscriberCountText": {"simpleText": "1.26M subscribers"}}},
          "attributedDescription": {"content": "UHD High Frame rate version of the iconic short film by Blender, Big Buck Bunny."}}},
        {"itemSectionRenderer": {"contents": []}}
        ]}}}}}
        """#

    private func object(_ text: String) -> [String: Any] {
        let parsed = try? JSONSerialization.jsonObject(with: Data(text.utf8))
        return parsed as? [String: Any] ?? [:]
    }

    @Test("It reads title, channel, view count, date and description from a WEB /next response")
    func parsesCapturedResponse() async {
        let details = await api.parseWatchDetails(from: object(Self.capturedWatchNext))
        #expect(
            details
                == WatchDetails(
                    title: "Big Buck Bunny 60fps 4K - Official Blender Foundation Short Film",
                    channelTitle: "Blender", channelId: "UCSMOQeBJ2RAnuFungnQOxLg", viewCount: 23_693_656,
                    publishedTimeText: "12 years ago",
                    description: "UHD High Frame rate version of the iconic short film by Blender, Big Buck Bunny."))
    }

    @Test("A response without a primary info renderer has no details")
    func missingPrimaryInfoGivesNil() async {
        let details = await api.parseWatchDetails(from: object(#"{"contents": {}}"#))
        #expect(details == nil)
    }

    @Test("Merging details replaces a placeholder title and keeps fields the details lack")
    func mergingReplacesPlaceholder() {
        var placeholder = Video(id: "aqz-KE-bpKQ", title: "aqz-KE-bpKQ", channelTitle: "")
        placeholder.publishedTimeText = "Yesterday"
        #expect(placeholder.hasPlaceholderTitle)
        let details = WatchDetails(
            title: "Big Buck Bunny", channelTitle: "Blender", channelId: "UC1", viewCount: 5,
            publishedTimeText: nil, description: nil)
        let merged = placeholder.merging(details)
        #expect(merged.title == "Big Buck Bunny")
        #expect(merged.channelTitle == "Blender")
        #expect(merged.publishedTimeText == "Yesterday")
        #expect(!merged.hasPlaceholderTitle)
    }
}
