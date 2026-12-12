import Foundation

public enum TranscriptIndex {

    /// The latest cue that has started, so the current line stays lit through gaps.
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
        return low > 0 ? low - 1 : nil
    }
}
