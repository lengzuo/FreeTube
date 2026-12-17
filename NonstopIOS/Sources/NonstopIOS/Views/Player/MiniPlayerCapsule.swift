#if os(iOS)
import SwiftUI

enum MiniPlayerDetail: Hashable {
    case caption(String)
    case channel(String)

    init(captionText: String?, channelTitle: String) {
        let caption = (captionText ?? "")
            .split(whereSeparator: \.isNewline)
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespaces)
        self = caption.isEmpty ? .channel(channelTitle) : .caption(caption)
    }

    var text: String {
        switch self {
        case .caption(let text), .channel(let text): text
        }
    }

    var isCaption: Bool {
        if case .caption = self { true } else { false }
    }
}

struct MiniPlayerCapsuleIDs {
    let bar: String
    let title: String
    let playPause: String
    let close: String
}

enum MiniPlayerCapsuleMetrics {
    static let height: CGFloat = 64
    static let outerInset: CGFloat = AppTheme.Space.s2
    static let reservedHeight: CGFloat = height + outerInset
    static let artworkSide: CGFloat = AppTheme.Space.s8
    static let artworkRadius: CGFloat = AppTheme.Radius.medium
    static let ringDiameter: CGFloat = 34
    static let ringLineWidth: CGFloat = 2.5

    static func progressFraction(currentTime: TimeInterval, duration: TimeInterval) -> Double {
        guard duration.isFinite, duration > 0, currentTime.isFinite else { return 0 }
        return min(max(currentTime / duration, 0), 1)
    }
}

struct MiniPlayerCapsule<Artwork: View>: View {
    let title: String
    let detail: MiniPlayerDetail
    let isPlaying: Bool
    let progress: Double
    let ids: MiniPlayerCapsuleIDs
    let onTogglePlayPause: () -> Void
    let onExpand: () -> Void
    let onClose: () -> Void
    @ViewBuilder let artwork: () -> Artwork

    private typealias Metrics = MiniPlayerCapsuleMetrics
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: AppTheme.Radius.large, style: .continuous)
    }

    var body: some View {
        HStack(spacing: AppTheme.Space.s3) {
            artwork()
                .frame(width: Metrics.artworkSide, height: Metrics.artworkSide)
                .clipShape(RoundedRectangle(cornerRadius: Metrics.artworkRadius, style: .continuous))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: AppTheme.Space.s1) {
                MarqueeText(text: title)
                    .font(AppTheme.Typography.bodyStrong)
                    .foregroundStyle(AppTheme.Palette.text)
                    .accessibilityIdentifier(ids.title)
                detailLine
            }

            playPauseButton
            closeButton
        }
        .padding(.leading, AppTheme.Space.s2)
        .padding(.trailing, AppTheme.Space.s2)
        .frame(height: Metrics.height)
        .background(AppTheme.Palette.raised, in: shape)
        .overlay { shape.strokeBorder(AppTheme.Palette.border, lineWidth: AppTheme.Layout.hairline) }
        .shadow(color: .black.opacity(0.6), radius: 12, x: 0, y: 8)
        .contentShape(shape)
        .onTapGesture(perform: onExpand)
        .padding(.horizontal, Metrics.outerInset)
        .padding(.bottom, Metrics.outerInset)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(ids.bar)
    }

    private var detailLine: some View {
        HStack(spacing: AppTheme.Space.s2) {
            if detail.isCaption {
                Text(verbatim: "CC")  // verbatim: international closed captions mark
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(AppTheme.Palette.textSecondary)
                    .padding(.horizontal, AppTheme.Space.s1)
                    .overlay {
                        RoundedRectangle(cornerRadius: AppTheme.Radius.xSmall, style: .continuous)
                            .strokeBorder(AppTheme.Palette.textMuted, lineWidth: AppTheme.Layout.hairline)
                    }
                    .accessibilityHidden(true)
            }
            ZStack(alignment: .leading) {
                Text(detail.text)
                    .font(AppTheme.Typography.small)
                    .lineLimit(1)
                    .foregroundStyle(AppTheme.Palette.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .id(detail)
                    .transition(.opacity)
            }
            .animation(.easeInOut(duration: 0.25), value: detail)
        }
    }

    private var playPauseButton: some View {
        Button(action: onTogglePlayPause) {
            ZStack {
                Circle()
                    .stroke(AppTheme.Palette.border, lineWidth: Metrics.ringLineWidth)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AppTheme.Palette.accent,
                        style: StrokeStyle(lineWidth: Metrics.ringLineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.25), value: progress)
                Image(systemName: isPlaying ? AppSymbol.pauseFill : AppSymbol.playFill)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppTheme.Palette.text)
            }
            .frame(width: Metrics.ringDiameter, height: Metrics.ringDiameter)
            .frame(
                minWidth: AppTheme.Layout.minimumTouchTarget,
                minHeight: AppTheme.Layout.minimumTouchTarget)
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .accessibilityIdentifier(ids.playPause)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: AppSymbol.xmark)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(AppTheme.Palette.textSecondary)
                .frame(
                    minWidth: AppTheme.Layout.minimumTouchTarget,
                    minHeight: AppTheme.Layout.minimumTouchTarget)
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .accessibilityIdentifier(ids.close)
    }
}
#endif
