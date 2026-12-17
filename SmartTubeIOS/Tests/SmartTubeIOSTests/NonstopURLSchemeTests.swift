import Foundation
import Testing

@testable import SmartTubeIOSCore

// MARK: - NonstopURLSchemeTests (#84)

@Suite("NonstopURLScheme.videoID(from:)")
struct NonstopURLSchemeTests {

    @Test("nonstop://video/VIDEO_ID extracts the video ID")
    func videoPathForm() throws {
        let url = try #require(URL(string: "nonstop://video/dQw4w9WgXcQ"))
        #expect(NonstopURLScheme.videoID(from: url) == "dQw4w9WgXcQ")
    }

    @Test("nonstop://watch?v=VIDEO_ID extracts the video ID")
    func watchQueryForm() throws {
        let url = try #require(URL(string: "nonstop://watch?v=dQw4w9WgXcQ"))
        #expect(NonstopURLScheme.videoID(from: url) == "dQw4w9WgXcQ")
    }

    @Test("nonstop://watch?v=VIDEO_ID with extra query params still extracts the video ID")
    func watchQueryFormWithExtraParams() throws {
        let url = try #require(URL(string: "nonstop://watch?list=PL123&v=dQw4w9WgXcQ&t=30"))
        #expect(NonstopURLScheme.videoID(from: url) == "dQw4w9WgXcQ")
    }

    @Test("a non-nonstop scheme returns nil")
    func wrongSchemeReturnsNil() throws {
        let url = try #require(URL(string: "https://video/dQw4w9WgXcQ"))
        #expect(NonstopURLScheme.videoID(from: url) == nil)
    }

    @Test("an unrecognized host returns nil")
    func unrecognizedHostReturnsNil() throws {
        let url = try #require(URL(string: "nonstop://channel/UC123"))
        #expect(NonstopURLScheme.videoID(from: url) == nil)
    }

    @Test("nonstop://watch with no v= query param returns nil")
    func watchWithoutVideoIDReturnsNil() throws {
        let url = try #require(URL(string: "nonstop://watch?list=PL123"))
        #expect(NonstopURLScheme.videoID(from: url) == nil)
    }

    @Test("nonstop://video/ with an empty path returns nil")
    func emptyVideoPathReturnsNil() throws {
        let url = try #require(URL(string: "nonstop://video/"))
        #expect(NonstopURLScheme.videoID(from: url) == nil)
    }
}

// MARK: - NonstopRouteTests (App Intents, Spotlight)

@Suite("NonstopRoute")
struct NonstopRouteTests {

    @Test(
        "every route survives a round trip through its URL",
        arguments: [
            NonstopRoute.video(id: "dQw4w9WgXcQ"),
            .search(query: "lofi hip hop & chill"),
            .section(.watchLater),
            .section(.subscriptions),
            .playWatchLater,
            .continueWatching,
            .channel(id: "UC_x5XG1OV2P6uZZ5FSM9Ttw"),
        ])
    func roundTrip(_ route: NonstopRoute) {
        #expect(NonstopRoute(url: route.url) == route)
    }

    @Test("existing video links still parse as video routes")
    func legacyVideoLinks() throws {
        #expect(NonstopRoute(url: try #require(URL(string: "nonstop://watch?v=abc123"))) == .video(id: "abc123"))
        #expect(NonstopRoute(url: try #require(URL(string: "nonstop://video/abc123"))) == .video(id: "abc123"))
    }

    @Test(
        "malformed or unknown links are rejected",
        arguments: [
            "nonstop://search", "nonstop://search?q=%20%20", "nonstop://section/nope",
            "nonstop://play/somethingelse", "nonstop://channel", "nonstop://unknown/x",
            "https://www.youtube.com/watch?v=abc123",
        ])
    func rejectsBadLinks(_ string: String) throws {
        #expect(NonstopRoute(url: try #require(URL(string: string))) == nil)
    }
}
