import Foundation

public enum TranscriptIndex {

    /// `cues` must be sorted by `startTime`.
    public static func activeCueIndex(cues: [CaptionCue], time: TimeInterval) -> Int? {
        var low = 0
        var high = cues.count
        while low < high {
            let middle = (low + high) / 2
            if cues[middle].startTime <= time {
                low = middle + 1
            } else {
                high = middle
            }
        }
        let latestStarted = low - 1
        guard latestStarted >= 0, time < cues[latestStarted].endTime else { return nil }
        return latestStarted
    }
}
