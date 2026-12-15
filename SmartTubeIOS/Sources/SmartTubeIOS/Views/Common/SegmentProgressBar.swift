import SmartTubeIOSCore
import SwiftUI

struct SegmentProgressBar: View {
    let progress: Double
    var marks: [SegmentBarMark] = []
    let height: CGFloat
    var trackColor: Color = AppTheme.Palette.track

    private static let playedHeightShareOverMarks: CGFloat = 0.5
    private static let markNotchWidth: CGFloat = 1
    private static let markMinimumWidth: CGFloat = 2
    private static let markMinimumContrast = 3.0

    var body: some View {
        let track = trackOverBackground
        let markColors = marks.map { Self.visibleColor(of: $0.category, on: track) }
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(trackColor))
            for (mark, color) in zip(marks, markColors) {
                let rect = Self.markRect(mark, in: size)
                context.fill(
                    Path(rect.insetBy(dx: -Self.markNotchWidth, dy: 0)), with: .color(AppTheme.Palette.background))
                context.fill(Path(rect), with: .color(color))
            }
            context.fill(Path(playedRect(in: size)), with: .color(AppTheme.Palette.accent))
        }
        .frame(height: height)
    }

    private func playedRect(in size: CGSize) -> CGRect {
        let fillHeight = marks.isEmpty ? size.height : size.height * Self.playedHeightShareOverMarks
        return CGRect(
            x: 0, y: (size.height - fillHeight) / 2, width: size.width * min(max(progress, 0), 1), height: fillHeight)
    }

    private static func visibleColor(of category: SponsorSegment.Category, on track: SRGBColor) -> Color {
        let shown = category.srgb.lightened(toContrast: markMinimumContrast, against: track)
        return Color(red: shown.red, green: shown.green, blue: shown.blue)
    }

    private var trackOverBackground: SRGBColor {
        let track = trackColor.resolve(in: EnvironmentValues())
        let opacity = Double(track.opacity)
        return SRGBColor(
            red: Double(track.red) * opacity, green: Double(track.green) * opacity, blue: Double(track.blue) * opacity)
    }

    private static func markRect(_ mark: SegmentBarMark, in size: CGSize) -> CGRect {
        let width = min(max(size.width * (mark.end - mark.start), markMinimumWidth), size.width)
        let x = min(max(size.width * mark.start, 0), size.width - width)
        return CGRect(x: x, y: 0, width: width, height: size.height)
    }
}
