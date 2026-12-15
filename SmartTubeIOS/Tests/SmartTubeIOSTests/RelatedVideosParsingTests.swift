import Foundation
import Testing

@testable import SmartTubeIOSCore

@Suite("Related videos parsing")
struct RelatedVideosParsingTests {

    private let api = InnerTubeAPI()

    private static let capturedFirstPage = #"""
        {"contents": {"twoColumnWatchNextResults": {"secondaryResults": {"secondaryResults": {"targetId": "watch-next-feed",
        "results": [
        {"lockupViewModel": {"contentId": "rDIhk-uEImg", "contentType": "LOCKUP_CONTENT_TYPE_VIDEO",
          "metadata": {"lockupMetadataViewModel": {"title": {"content": "The Kite | Stop-Motion Short Film"},
            "metadata": {"contentMetadataViewModel": {"metadataRows": [{"metadataParts": [{"text": {"content": "Short of the Week"}}]}]}}}},
          "rendererContext": {"commandContext": {"onTap": {"innertubeCommand": {"watchEndpoint": {"videoId": "rDIhk-uEImg"}}}}}}},
        {"lockupViewModel": {"contentId": "YHv3R29-3qc", "contentType": "LOCKUP_CONTENT_TYPE_VIDEO",
          "metadata": {"lockupMetadataViewModel": {"title": {"content": "Pingu Cooks His Favorite Meals"},
            "metadata": {"contentMetadataViewModel": {"metadataRows": [{"metadataParts": [{"text": {"content": "Pingu - Official Channel"}}]}]}}}},
          "rendererContext": {"commandContext": {"onTap": {"innertubeCommand": {"watchEndpoint": {"videoId": "YHv3R29-3qc"}}}}}}},
        {"reelShelfRenderer": {"title": {"runs": [{"text": "Shorts"}]}, "items": [{"shortsLockupViewModel": {
          "entityId": "shorts-shelf-item-3jOPks7goKk",
          "onTap": {"innertubeCommand": {"reelWatchEndpoint": {"videoId": "3jOPks7goKk"}}}}}]}},
        {"continuationItemRenderer": {"trigger": "CONTINUATION_TRIGGER_ON_ITEM_SHOWN",
          "continuationEndpoint": {"continuationCommand": {"token": "WATCH_NEXT_TOKEN_1",
            "request": "CONTINUATION_REQUEST_TYPE_WATCH_NEXT"}},
          "button": {"buttonRenderer": {"text": {"runs": [{"text": "Show more"}]}, "command": {"continuationCommand": {
            "token": "WATCH_NEXT_TOKEN_1", "request": "CONTINUATION_REQUEST_TYPE_WATCH_NEXT"}}}}}}
        ]}}}}}
        """#

    private static let capturedContinuationPage = #"""
        {"onResponseReceivedEndpoints": [{"appendContinuationItemsAction": {"targetId": "watch-next-feed",
        "continuationItems": [
        {"lockupViewModel": {"contentId": "NCpDVdrk65Q", "contentType": "LOCKUP_CONTENT_TYPE_VIDEO",
          "metadata": {"lockupMetadataViewModel": {"title": {"content": "The most unhinged moments from the Minions"},
            "metadata": {"contentMetadataViewModel": {"metadataRows": [{"metadataParts": [{"text": {"content": "Boxoffice Animation"}}]}]}}}},
          "rendererContext": {"commandContext": {"onTap": {"innertubeCommand": {"watchEndpoint": {"videoId": "NCpDVdrk65Q"}}}}}}},
        {"lockupViewModel": {"contentId": "to8yh83jlXg", "contentType": "LOCKUP_CONTENT_TYPE_VIDEO",
          "metadata": {"lockupMetadataViewModel": {"title": {"content": "Overwatch Animated Short | The Last Bastion"},
            "metadata": {"contentMetadataViewModel": {"metadataRows": [{"metadataParts": [{"text": {"content": "PlayOverwatch"}}]}]}}}},
          "rendererContext": {"commandContext": {"onTap": {"innertubeCommand": {"watchEndpoint": {"videoId": "to8yh83jlXg"}}}}}}},
        {"continuationItemRenderer": {"trigger": "CONTINUATION_TRIGGER_ON_ITEM_SHOWN",
          "continuationEndpoint": {"continuationCommand": {"token": "WATCH_NEXT_TOKEN_2",
            "request": "CONTINUATION_REQUEST_TYPE_WATCH_NEXT"}}}}
        ]}}]}
        """#

    private func lockup(_ id: String, contentType: String = "LOCKUP_CONTENT_TYPE_VIDEO") -> [String: Any] {
        [
            "lockupViewModel": [
                "contentType": contentType,
                "rendererContext": [
                    "commandContext": ["onTap": ["innertubeCommand": ["watchEndpoint": ["videoId": id]]]]
                ],
                "metadata": ["lockupMetadataViewModel": ["title": ["content": "Title \(id)"]]],
            ]
        ]
    }

    private func object(_ text: String) -> [String: Any] {
        let parsed = try? JSONSerialization.jsonObject(with: Data(text.utf8))
        return parsed as? [String: Any] ?? [:]
    }

    private func compact(_ id: String) -> [String: Any] {
        ["compactVideoRenderer": ["videoId": id, "title": ["simpleText": "Title \(id)"]]]
    }

    private func continuationItem(_ token: String) -> [String: Any] {
        [
            "continuationItemRenderer": [
                "continuationEndpoint": ["continuationCommand": ["token": token]]
            ]
        ]
    }

    private func nextResponse(results: [[String: Any]]) -> [String: Any] {
        [
            "contents": [
                "twoColumnWatchNextResults": [
                    "secondaryResults": ["secondaryResults": ["results": results]]
                ]
            ]
        ]
    }

    private func continuationResponse(items: [[String: Any]]) -> [String: Any] {
        ["onResponseReceivedEndpoints": [["appendContinuationItemsAction": ["continuationItems": items]]]]
    }

    @Test("A captured first page returns its videos in order and the continuation token")
    func capturedFirstPage() async {
        let page = await api.parseRelatedVideos(from: object(Self.capturedFirstPage))
        #expect(page.videos.map(\.id) == ["rDIhk-uEImg", "YHv3R29-3qc"])
        #expect(page.videos.first?.channelTitle == "Short of the Week")
        #expect(page.continuationToken == "WATCH_NEXT_TOKEN_1")
    }

    @Test("Items wrapped in an item section after a chip cloud give their videos and token")
    func wrappedFirstPage() async {
        let section: [String: Any] = [
            "itemSectionRenderer": [
                "contents": [lockup("a"), lockup("b"), continuationItem("TOKEN_W")], "targetId": "watch-next-feed",
            ]
        ]
        let json = nextResponse(results: [["relatedChipCloudRenderer": ["content": [:]]], section])
        let page = await api.parseRelatedVideos(from: json)
        #expect(page.videos.map(\.id) == ["a", "b"])
        #expect(page.continuationToken == "TOKEN_W")
    }

    @Test("A token held only by the Show more button is found")
    func buttonOnlyToken() async {
        let item: [String: Any] = [
            "continuationItemRenderer": [
                "button": ["buttonRenderer": ["command": ["continuationCommand": ["token": "TOKEN_B"]]]]
            ]
        ]
        let page = await api.parseRelatedVideos(from: nextResponse(results: [lockup("a"), item]))
        #expect(page.continuationToken == "TOKEN_B")
    }

    @Test("A first page without a continuation item has no token")
    func firstPageWithoutToken() async {
        let page = await api.parseRelatedVideos(from: nextResponse(results: [lockup("a")]))
        #expect(page.videos.map(\.id) == ["a"])
        #expect(page.continuationToken == nil)
    }

    @Test("Older compactVideoRenderer items are parsed")
    func compactVideoRendererItems() async {
        let page = await api.parseRelatedVideos(from: nextResponse(results: [compact("old1"), continuationItem("T")]))
        #expect(page.videos.map(\.id) == ["old1"])
        #expect(page.videos.first?.title == "Title old1")
        #expect(page.continuationToken == "T")
    }

    @Test("Lockups that are not videos are excluded")
    func nonVideoLockupsExcluded() async {
        let results = [
            lockup("keep"), lockup("short", contentType: "LOCKUP_CONTENT_TYPE_SHORTS"),
            lockup("list", contentType: "LOCKUP_CONTENT_TYPE_PLAYLIST"),
        ]
        let page = await api.parseRelatedVideos(from: nextResponse(results: results))
        #expect(page.videos.map(\.id) == ["keep"])
    }

    @Test(
        "An empty or malformed first-page response gives an empty page",
        arguments: ["{}", #"{"contents":"oops"}"#, #"{"contents":{"twoColumnWatchNextResults":{}}}"#])
    func emptyAndMalformedFirstPage(text: String) async {
        let page = await api.parseRelatedVideos(from: object(text))
        #expect(page.videos.isEmpty)
        #expect(page.continuationToken == nil)
    }

    @Test("A response without the secondary results falls back to a tree search and has no token")
    func fallbackTreeSearch() async {
        let json: [String: Any] = ["somewhere": ["deep": [lockup("x")]]]
        let page = await api.parseRelatedVideos(from: json)
        #expect(page.videos.map(\.id) == ["x"])
        #expect(page.continuationToken == nil)
    }

    @Test("A captured continuation page returns its videos and the next token")
    func capturedContinuationPage() async {
        let page = await api.parseRelatedContinuation(from: object(Self.capturedContinuationPage))
        #expect(page.videos.map(\.id) == ["NCpDVdrk65Q", "to8yh83jlXg"])
        #expect(page.continuationToken == "WATCH_NEXT_TOKEN_2")
    }

    @Test("A continuation page whose items are wrapped in an item section gives its videos and token")
    func wrappedContinuationPage() async {
        let section: [String: Any] = ["itemSectionRenderer": ["contents": [lockup("c"), continuationItem("TOKEN_3")]]]
        let page = await api.parseRelatedContinuation(from: continuationResponse(items: [section]))
        #expect(page.videos.map(\.id) == ["c"])
        #expect(page.continuationToken == "TOKEN_3")
    }

    @Test("The last continuation page has no token")
    func continuationPageWithoutToken() async {
        let page = await api.parseRelatedContinuation(from: continuationResponse(items: [lockup("z")]))
        #expect(page.videos.map(\.id) == ["z"])
        #expect(page.continuationToken == nil)
    }

    @Test("Shorts lockups are excluded from a continuation page")
    func continuationExcludesShorts() async {
        let items = [lockup("s", contentType: "LOCKUP_CONTENT_TYPE_SHORTS"), lockup("v")]
        let page = await api.parseRelatedContinuation(from: continuationResponse(items: items))
        #expect(page.videos.map(\.id) == ["v"])
    }

    @Test(
        "An empty or malformed continuation response gives an empty page",
        arguments: ["{}", #"{"onResponseReceivedEndpoints":"oops"}"#, #"{"onResponseReceivedEndpoints":[{}]}"#])
    func emptyAndMalformedContinuation(text: String) async {
        let page = await api.parseRelatedContinuation(from: object(text))
        #expect(page.videos.isEmpty)
        #expect(page.continuationToken == nil)
    }
}
