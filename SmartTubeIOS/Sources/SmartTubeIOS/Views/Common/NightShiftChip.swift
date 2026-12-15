import SwiftUI

struct NightShiftChip: View {
    let title: String
    let isSelected: Bool
    var identifier = ""
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppTheme.Typography.smallStrong)
                .padding(.horizontal, AppTheme.Space.s3)
                .frame(minHeight: AppTheme.Layout.minimumTouchTarget)
                .background(
                    isSelected ? AppTheme.Palette.accentFill : AppTheme.Palette.raised,
                    in: Capsule()
                )
                .foregroundStyle(isSelected ? AppTheme.Palette.onAccent : AppTheme.Palette.text)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        .accessibilityIdentifier(identifier)
    }
}
