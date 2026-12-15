import Foundation

public struct SegmentBarMark: Equatable, Sendable {
    public let start: Double
    public let end: Double
    public let category: SponsorSegment.Category

    public init(start: Double, end: Double, category: SponsorSegment.Category) {
        self.start = start
        self.end = end
        self.category = category
    }
}

public enum SegmentBarGeometry {
    public static func progress(currentTime: TimeInterval, duration: TimeInterval) -> Double {
        guard isKnown(duration), currentTime.isFinite else { return 0 }
        return clampedFraction(currentTime / duration)
    }

    public static func marks(for segments: [SponsorSegment], duration: TimeInterval) -> [SegmentBarMark] {
        guard isKnown(duration) else { return [] }
        return
            segments
            .filter { $0.start.isFinite && $0.end.isFinite && $0.start <= $0.end }
            .filter { $0.start < duration && $0.end > 0 }
            .sorted { $0.start < $1.start }
            .map {
                SegmentBarMark(
                    start: clampedFraction($0.start / duration), end: clampedFraction($0.end / duration),
                    category: $0.category)
            }
    }

    private static func isKnown(_ duration: TimeInterval) -> Bool {
        duration.isFinite && duration > 0
    }

    private static func clampedFraction(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
