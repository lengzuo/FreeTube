import Foundation
import Testing

@testable import SmartTubeIOS
@testable import SmartTubeIOSCore

@MainActor
@Suite("A load reports a failure to the router only before its first ready item (ADR-0007)")
struct LoadFailureReportingTests {

    private func makeViewModel(reports: @escaping (Video) -> Void) -> PlaybackViewModel {
        let vm = PlaybackViewModel()
        vm.currentVideo = Video(id: "abc", title: "Test", channelTitle: "Ch", thumbnailURL: nil)
        vm.onLoadFailure = { video, _ in reports(video) }
        return vm
    }

    @Test func errorBeforeAnyReadyItemIsReported() {
        var reported: [String] = []
        let vm = makeViewModel { reported.append($0.id) }
        vm.error = URLError(.badServerResponse)
        #expect(reported == ["abc"])
    }

    @Test func errorAfterTheFirstReadyItemIsNotReported() {
        var reported: [String] = []
        let vm = makeViewModel { reported.append($0.id) }
        vm.markItemReady()
        vm.error = URLError(.badServerResponse)
        #expect(reported.isEmpty)
    }
}
