#if os(iOS)
import SwiftUI

struct HomeTitleBar: View {
    let isRefreshing: Bool
    let onRefresh: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Metrics {
        static let symbolSize: CGFloat = 28
        static let refreshIconSize: CGFloat = 20
        static let turnDuration: TimeInterval = 1
    }

    var body: some View {
        HStack(spacing: AppTheme.Space.s2) {
            BrandMark.symbolCentreLine
                .stroke(
                    AppTheme.Palette.accent,
                    style: StrokeStyle(
                        lineWidth: Metrics.symbolSize * BrandMark.symbolStrokeRatio,
                        lineCap: .round, lineJoin: .round)
                )
                .frame(width: Metrics.symbolSize, height: Metrics.symbolSize)
                .accessibilityHidden(true)
            Text(verbatim: "Nonstop")  // verbatim: brand name
                .font(AppTheme.Typography.h3)
                .foregroundStyle(AppTheme.Palette.text)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            refreshButton
        }
        .padding(.leading, AppTheme.Layout.pageMargin)
        .padding(.trailing, AppTheme.Space.s2)
        .background(AppTheme.Palette.background)
        .accessibilityIdentifier(AccessibilityID.Home.titleBar)
    }

    private var refreshButton: some View {
        Button(action: onRefresh) {
            Image(systemName: AppSymbol.refresh)
                .font(.system(size: Metrics.refreshIconSize, weight: .semibold))
                .foregroundStyle(isRefreshing ? AppTheme.Palette.accent : AppTheme.Palette.text)
                .rotationEffect(.degrees(isTurning ? 360 : 0))
                .animation(turnAnimation, value: isTurning)
                .frame(
                    width: AppTheme.Layout.minimumTouchTarget,
                    height: AppTheme.Layout.minimumTouchTarget
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isRefreshing)
        .accessibilityLabel(Text("Refresh", bundle: .module))
        .accessibilityIdentifier(AccessibilityID.Home.refreshButton)
    }

    private var isTurning: Bool { isRefreshing && !reduceMotion }

    private var turnAnimation: Animation {
        isTurning ? .linear(duration: Metrics.turnDuration).repeatForever(autoreverses: false) : .default
    }
}
#endif
