import SwiftUI

struct PrimaryActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.Typography.bodyStrong)
            .foregroundStyle(AppTheme.Palette.onAccent)
            .padding(.horizontal, AppTheme.Space.s5)
            .frame(minHeight: AppTheme.Layout.minimumTouchTarget)
            .background(AppTheme.Palette.accentFill, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

struct SecondaryActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.Typography.bodyStrong)
            .foregroundStyle(AppTheme.Palette.text)
            .padding(.horizontal, AppTheme.Space.s5)
            .frame(minHeight: AppTheme.Layout.minimumTouchTarget)
            .background(AppTheme.Palette.raised, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

extension ButtonStyle where Self == PrimaryActionButtonStyle {
    static var primaryAction: PrimaryActionButtonStyle { PrimaryActionButtonStyle() }
}

extension ButtonStyle where Self == SecondaryActionButtonStyle {
    static var secondaryAction: SecondaryActionButtonStyle { SecondaryActionButtonStyle() }
}
