import Foundation
import Testing

@testable import SmartTubeIOSCore

@Suite("Segment bar geometry")
struct SegmentBarGeometryTests {

    private func segment(
        _ start: Double, _ end: Double, _ category: SponsorSegment.Category = .sponsor
    )
        -> SponsorSegment
    {
        SponsorSegment(start: start, end: end, category: category)
    }

    @Test("Progress is the played share of the duration")
    func progressFraction() {
        #expect(SegmentBarGeometry.progress(currentTime: 30, duration: 120) == 0.25)
    }

    @Test("Progress stays within 0 and 1")
    func progressClamps() {
        #expect(SegmentBarGeometry.progress(currentTime: -5, duration: 120) == 0)
        #expect(SegmentBarGeometry.progress(currentTime: 500, duration: 120) == 1)
    }

    @Test(
        "Progress is 0 while the duration is unknown",
        arguments: [0, -1, Double.nan, Double.infinity])
    func progressUnknownDuration(duration: Double) {
        #expect(SegmentBarGeometry.progress(currentTime: 30, duration: duration) == 0)
    }

    @Test("Progress is 0 for a time that is not a number")
    func progressInvalidTime() {
        #expect(SegmentBarGeometry.progress(currentTime: .nan, duration: 120) == 0)
    }

    @Test("Marks are fractions of the duration and keep their category")
    func marksFractions() {
        let marks = SegmentBarGeometry.marks(for: [segment(0, 30, .intro), segment(60, 90)], duration: 120)
        #expect(
            marks == [
                SegmentBarMark(start: 0, end: 0.25, category: .intro),
                SegmentBarMark(start: 0.5, end: 0.75, category: .sponsor),
            ])
    }

    @Test("A segment that runs past the end is cut at the end")
    func marksClampToEnd() {
        let marks = SegmentBarGeometry.marks(for: [segment(90, 200)], duration: 120)
        #expect(marks == [SegmentBarMark(start: 0.75, end: 1, category: .sponsor)])
    }

    @Test("Segments outside the video or with an end before the start are dropped")
    func marksDropInvalid() {
        let marks = SegmentBarGeometry.marks(
            for: [segment(130, 140), segment(-10, 0), segment(50, 40), segment(.nan, 10)], duration: 120)
        #expect(marks.isEmpty)
    }

    @Test("A highlight point inside the video stays as a mark")
    func marksKeepPoint() {
        let marks = SegmentBarGeometry.marks(for: [segment(60, 60, .poiHighlight)], duration: 120)
        #expect(marks == [SegmentBarMark(start: 0.5, end: 0.5, category: .poiHighlight)])
    }

    @Test("Overlapping segments are all kept, ordered by start")
    func marksOverlap() {
        let marks = SegmentBarGeometry.marks(
            for: [segment(60, 100, .selfPromo), segment(30, 80)], duration: 120)
        #expect(marks.map(\.category) == [.sponsor, .selfPromo])
        #expect(marks.map(\.start) == [0.25, 0.5])
    }

    @Test("No marks while the duration is unknown")
    func marksUnknownDuration() {
        #expect(SegmentBarGeometry.marks(for: [segment(0, 10)], duration: 0).isEmpty)
    }
}
