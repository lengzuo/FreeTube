import Testing

@testable import SmartTubeIOSCore

@Suite("Only a stream that is live now counts as live")
struct LiveNowParsingTests {

    @Test func pastStreamIsNotLive() {
        let details: [String: Any] = ["isLiveContent": true, "lengthSeconds": "1344"]
        #expect(InnerTubeAPI.isLiveNow(details) == false)
    }

    @Test func streamLiveNowIsLive() {
        let details: [String: Any] = ["isLiveContent": true, "isLive": true]
        #expect(InnerTubeAPI.isLiveNow(details) == true)
    }

    @Test func uploadIsNotLive() {
        let details: [String: Any] = ["isLiveContent": false]
        #expect(InnerTubeAPI.isLiveNow(details) == false)
    }
}
