#if os(iOS)
import SmartTubeIOSCore
import SwiftUI
import UIKit

enum PortraitControlStripLayout {
    static let maximumTypeSize = DynamicTypeSize.xxxLarge
    static let disabledOpacity: Double = 0.4
    static let speedLabelMinimumScale: CGFloat = 0.7
    private static let baseHeight: CGFloat = 52

    static func height(for typeSize: DynamicTypeSize) -> CGFloat {
        let category = UIContentSizeCategory(min(typeSize, maximumTypeSize))
        let traits = UITraitCollection(preferredContentSizeCategory: category)
        return UIFontMetrics(forTextStyle: .body).scaledValue(for: baseHeight, compatibleWith: traits)
    }

    static func seekBackSymbol(seconds: Int) -> String { "gobackward.\(seconds)" }
    static func seekForwardSymbol(seconds: Int) -> String { "goforward.\(seconds)" }
}

struct PortraitControlStrip<Trailing: View>: View {
    let identifiers: AccessibilityID.PlayerStrip
    let seekBackSeconds: Int
    let seekForwardSeconds: Int
    let hasPrevious: Bool
    let hasNext: Bool
    let onBack: () -> Void
    let onPrevious: () -> Void
    let onSeekBack: () -> Void
    let onSeekForward: () -> Void
    let onNext: () -> Void
    @ViewBuilder let trailing: Trailing

    @Environment(\.playerControlStripHeight) private var height

    var body: some View {
        HStack(spacing: 0) {
            stripButton(
                symbol: AppSymbol.chevronDown, label: Text("Back", bundle: .module), identifier: identifiers.back,
                action: onBack)
            Spacer(minLength: 0)
            stripButton(
                symbol: AppSymbol.previousTrack, label: Text("Previous video", bundle: .module),
                identifier: identifiers.previous, isEnabled: hasPrevious, action: onPrevious)
            stripButton(
                symbol: PortraitControlStripLayout.seekBackSymbol(seconds: seekBackSeconds),
                label: Text("Seek back \(seekBackSeconds) seconds", bundle: .module),
                identifier: identifiers.seekBack, action: onSeekBack)
            stripButton(
                symbol: PortraitControlStripLayout.seekForwardSymbol(seconds: seekForwardSeconds),
                label: Text("Seek forward \(seekForwardSeconds) seconds", bundle: .module),
                identifier: identifiers.seekForward, action: onSeekForward)
            stripButton(
                symbol: AppSymbol.nextTrack, label: Text("Next video", bundle: .module),
                identifier: identifiers.next, isEnabled: hasNext, action: onNext)
            Spacer(minLength: 0)
            trailing
        }
        .padding(.horizontal, AppTheme.Space.s1)
        .frame(height: height)
        .background(AppTheme.Palette.background)
        .environment(\.colorScheme, .dark)
        .dynamicTypeSize(...PortraitControlStripLayout.maximumTypeSize)
    }

    private func stripButton(
        symbol: String, label: Text, identifier: String, isEnabled: Bool = true, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(AppTheme.Typography.h4)
                .foregroundStyle(AppTheme.Palette.text)
                .frame(
                    width: AppTheme.Layout.minimumTouchTarget, height: AppTheme.Layout.minimumTouchTarget
                )
                .contentShape(Rectangle())
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : PortraitControlStripLayout.disabledOpacity)
        .accessibilityLabel(label)
        .accessibilityIdentifier(identifier)
    }
}

struct PortraitStripSpeedLabel: View {
    let speed: Double

    static func title(for speed: Double) -> Text {
        speed == 1.0
            ? Text("Normal (1\u{d7})", bundle: .module)
            : Text("\(speed, specifier: "%.2g")\u{d7}", bundle: .module)
    }

    var body: some View {
        Self.title(for: speed)
            .font(AppTheme.Typography.smallStrong)
            .foregroundStyle(AppTheme.Palette.text)
            .lineLimit(1)
            .minimumScaleFactor(PortraitControlStripLayout.speedLabelMinimumScale)
            .padding(.horizontal, AppTheme.Space.s3)
            .frame(minHeight: AppTheme.Layout.minimumTouchTarget)
            .background(AppTheme.Palette.raised, in: Capsule())
            .overlay(Capsule().strokeBorder(AppTheme.Palette.border))
            .contentShape(Capsule())
    }
}

struct PortraitStripMoreLabel: View {
    var body: some View {
        Image(systemName: AppSymbol.more)
            .font(AppTheme.Typography.smallStrong)
            .foregroundStyle(AppTheme.Palette.text)
            .frame(width: AppTheme.Layout.minimumTouchTarget, height: AppTheme.Layout.minimumTouchTarget)
            .contentShape(Rectangle())
    }
}
#endif
