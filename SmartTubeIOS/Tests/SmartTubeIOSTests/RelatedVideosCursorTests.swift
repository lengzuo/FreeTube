import Testing

@testable import SmartTubeIOSCore

@Suite("Related videos cursor")
struct RelatedVideosCursorTests {

    @Test("NextInfo with a related token starts a watch-next cursor")
    func nextInfoWithToken() {
        let info = NextInfo(relatedVideos: [], likeStatus: .none, chapters: [], relatedContinuationToken: "TOK")
        #expect(RelatedVideosCursor(nextInfo: info) == .watchNext(token: "TOK"))
    }

    @Test("NextInfo without a related token gives no cursor")
    func nextInfoWithoutToken() {
        let info = NextInfo(relatedVideos: [], likeStatus: .none, chapters: [], relatedContinuationToken: nil)
        #expect(RelatedVideosCursor(nextInfo: info) == nil)
    }

    @Test("Search results with a next page token start a search cursor")
    func searchResultsWithToken() {
        let results = VideoGroup(nextPageToken: "PAGE2")
        #expect(RelatedVideosCursor(searchQuery: "cats", results: results) == .search(query: "cats", token: "PAGE2"))
    }

    @Test("Search results without a next page token give no cursor")
    func searchResultsWithoutToken() {
        #expect(RelatedVideosCursor(searchQuery: "cats", results: VideoGroup()) == nil)
    }
}
