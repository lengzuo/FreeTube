#if !os(tvOS)
import Foundation
import Testing

@testable import SmartTubeIOSCore
@testable import SmartTubeIOS

@Suite("TOS SponsorBlock manual skip", .serialized)
@MainActor
struct TOSSponsorBlockManualSkipTests {
    private let segment = SponsorSegment(start: 10, end: 30, category: .sponsor)

    private func makeVM() -> TOSPlayerViewModel {
        let vm = TOSPlayerViewModel(videoId: "test_manual_skip", api: InnerTubeAPI())
        var settings = AppSettings()
        settings.sponsorBlockEnabled = true
        settings.sponsorBlockActions = [.sponsor: .showToast]
        vm.updateSettings(settings)
        vm.sponsorSegments = [segment]
        return vm
    }

    @Test("A tick inside the segment shows the skip toast")
    func tickInsideShowsToast() {
        let vm = makeVM()
        vm.checkSponsorSkip(at: 15)
        #expect(vm.currentToastSegment == segment)
    }

    @Test("Ticks that arrive before the skip seek lands do not show the toast again")
    func ticksBeforeSeekLandsKeepToastHidden() {
        let vm = makeVM()
        vm.checkSponsorSkip(at: 15)
        vm.skipManually(segment)
        vm.checkSponsorSkip(at: 15.25)
        vm.checkSponsorSkip(at: 15.5)
        #expect(vm.currentToastSegment == nil)
    }

    @Test("A refetched copy of the skipped segment stays hidden")
    func refetchedCopyStaysHidden() {
        let vm = makeVM()
        vm.checkSponsorSkip(at: 15)
        vm.skipManually(segment)
        vm.sponsorSegments = [SponsorSegment(start: 10, end: 30, category: .sponsor)]
        vm.checkSponsorSkip(at: 15.25)
        #expect(vm.currentToastSegment == nil)
    }

    @Test("After playback passes the segment, entering it again shows the toast")
    func reenteringAfterLandingShowsToast() {
        let vm = makeVM()
        vm.checkSponsorSkip(at: 15)
        vm.skipManually(segment)
        vm.checkSponsorSkip(at: 30)
        vm.checkSponsorSkip(at: 12)
        #expect(vm.currentToastSegment == segment)
    }

    @Test("A later seek back into the segment shows the toast")
    func seekBackShowsToast() {
        let vm = makeVM()
        vm.checkSponsorSkip(at: 15)
        vm.skipManually(segment)
        vm.seekTo(12)
        vm.checkSponsorSkip(at: 12)
        #expect(vm.currentToastSegment == segment)
    }
}
#endif
