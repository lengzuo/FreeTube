import Testing

@testable import SmartTubeIOSCore

@Suite("AVPlayerFallbackMarks hands a video to TOS once per session (ADR-0010)")
struct AVPlayerFallbackMarksTests {

    private func attempt(
        _ videoId: String, isStillOpen: Bool = true, itemBecameReady: Bool = false, tosAvailable: Bool = true
    ) -> AVPlayerFallbackMarks.Attempt {
        AVPlayerFallbackMarks.Attempt(
            videoId: videoId, isStillOpen: isStillOpen, itemBecameReady: itemBecameReady, tosAvailable: tosAvailable)
    }

    @Test func failedAttemptHandsOverAndMarksTheVideo() {
        var marks = AVPlayerFallbackMarks()
        let handedOver = marks.handOverToTOS(after: attempt("a"))
        #expect(handedOver)
        #expect(marks.contains("a"))
    }

    @Test func secondReportForTheSameVideoDoesNotHandOverAgain() {
        var marks = AVPlayerFallbackMarks()
        _ = marks.handOverToTOS(after: attempt("a"))
        let handedOver = marks.handOverToTOS(after: attempt("a"))
        #expect(!handedOver)
    }

    @Test func markSurvivesOpeningOtherVideos() {
        var marks = AVPlayerFallbackMarks()
        _ = marks.handOverToTOS(after: attempt("a"))
        _ = marks.handOverToTOS(after: attempt("b"))
        #expect(marks.contains("a"))
        #expect(marks.contains("b"))
    }

    @Test func readyItemNeverHandsOver() {
        var marks = AVPlayerFallbackMarks()
        let handedOver = marks.handOverToTOS(after: attempt("a", itemBecameReady: true))
        #expect(!handedOver)
        #expect(!marks.contains("a"))
    }

    @Test func closedOrReplacedVideoDoesNotHandOver() {
        var marks = AVPlayerFallbackMarks()
        let handedOver = marks.handOverToTOS(after: attempt("a", isStillOpen: false))
        #expect(!handedOver)
        #expect(!marks.contains("a"))
    }

    @Test func missingTOSDoesNotHandOver() {
        var marks = AVPlayerFallbackMarks()
        let handedOver = marks.handOverToTOS(after: attempt("a", tosAvailable: false))
        #expect(!handedOver)
    }

    @Test func startBudgetIsTenSeconds() {
        #expect(PlaybackTuning.avPlayerStartBudget == .seconds(10))
    }
}
