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

    /// Auto-generated tracks repeat the previous cue's last line above each new line.
    public static func removingRollingRepeats(_ cues: [CaptionCue]) -> [CaptionCue] {
        var previousLastLine: String?
        return cues.compactMap { cue in
            let lines = cue.text.components(separatedBy: "\n")
            let newLines = lines.first == previousLastLine ? Array(lines.dropFirst()) : lines
            previousLastLine = lines.last
            guard !newLines.isEmpty else { return nil }
            return CaptionCue(
                startTime: cue.startTime, endTime: cue.endTime, text: newLines.joined(separator: "\n"))
        }
    }
}
