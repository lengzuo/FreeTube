import Foundation
import Testing

@testable import SmartTubeIOSCore

// MARK: - FreeTubeURLSchemeTests (#84)

@Suite("FreeTubeURLScheme.videoID(from:)")
struct FreeTubeURLSchemeTests {

    @Test("freetube://video/VIDEO_ID extracts the video ID")
    func videoPathForm() throws {
        let url = try #require(URL(string: "freetube://video/dQw4w9WgXcQ"))
        #expect(FreeTubeURLScheme.videoID(from: url) == "dQw4w9WgXcQ")
    }

    @Test("freetube://watch?v=VIDEO_ID extracts the video ID")
    func watchQueryForm() throws {
        let url = try #require(URL(string: "freetube://watch?v=dQw4w9WgXcQ"))
        #expect(FreeTubeURLScheme.videoID(from: url) == "dQw4w9WgXcQ")
    }

    @Test("freetube://watch?v=VIDEO_ID with extra query params still extracts the video ID")
    func watchQueryFormWithExtraParams() throws {
        let url = try #require(URL(string: "freetube://watch?list=PL123&v=dQw4w9WgXcQ&t=30"))
        #expect(FreeTubeURLScheme.videoID(from: url) == "dQw4w9WgXcQ")
    }

    @Test("a non-freetube scheme returns nil")
    func wrongSchemeReturnsNil() throws {
        let url = try #require(URL(string: "https://video/dQw4w9WgXcQ"))
        #expect(FreeTubeURLScheme.videoID(from: url) == nil)
    }

    @Test("an unrecognized host returns nil")
    func unrecognizedHostReturnsNil() throws {
        let url = try #require(URL(string: "freetube://channel/UC123"))
        #expect(FreeTubeURLScheme.videoID(from: url) == nil)
    }

    @Test("freetube://watch with no v= query param returns nil")
    func watchWithoutVideoIDReturnsNil() throws {
        let url = try #require(URL(string: "freetube://watch?list=PL123"))
        #expect(FreeTubeURLScheme.videoID(from: url) == nil)
    }

    @Test("freetube://video/ with an empty path returns nil")
    func emptyVideoPathReturnsNil() throws {
        let url = try #require(URL(string: "freetube://video/"))
        #expect(FreeTubeURLScheme.videoID(from: url) == nil)
    }
}

// MARK: - FreeTubeRouteTests (App Intents, Spotlight)

@Suite("FreeTubeRoute")
struct FreeTubeRouteTests {

    @Test(
        "every route survives a round trip through its URL",
        arguments: [
            FreeTubeRoute.video(id: "dQw4w9WgXcQ"),
            .search(query: "lofi hip hop & chill"),
            .section(.watchLater),
            .section(.subscriptions),
            .playWatchLater,
            .continueWatching,
            .channel(id: "UC_x5XG1OV2P6uZZ5FSM9Ttw"),
        ])
    func roundTrip(_ route: FreeTubeRoute) {
        #expect(FreeTubeRoute(url: route.url) == route)
    }

    @Test("existing video links still parse as video routes")
    func legacyVideoLinks() throws {
        #expect(FreeTubeRoute(url: try #require(URL(string: "freetube://watch?v=abc123"))) == .video(id: "abc123"))
        #expect(FreeTubeRoute(url: try #require(URL(string: "freetube://video/abc123"))) == .video(id: "abc123"))
    }

    @Test(
        "malformed or unknown links are rejected",
        arguments: [
            "freetube://search", "freetube://search?q=%20%20", "freetube://section/nope",
            "freetube://play/somethingelse", "freetube://channel", "freetube://unknown/x",
            "https://www.youtube.com/watch?v=abc123",
        ])
    func rejectsBadLinks(_ string: String) throws {
        #expect(FreeTubeRoute(url: try #require(URL(string: string))) == nil)
    }
}
