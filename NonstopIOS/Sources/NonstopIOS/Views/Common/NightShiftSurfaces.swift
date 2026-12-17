import SwiftUI

extension View {
    func nightShiftPage() -> some View {
        background(AppTheme.Palette.background.ignoresSafeArea())
    }

    func nightShiftList() -> some View {
        #if os(tvOS)
        background(AppTheme.Palette.background.ignoresSafeArea())
        #else
        scrollContentBackground(.hidden)
            .listRowSeparatorTint(AppTheme.Palette.border)
            .background(AppTheme.Palette.background.ignoresSafeArea())
        #endif
    }

    func nightShiftPlainRow() -> some View {
        #if os(tvOS)
        self
        #else
        listRowInsets(
            EdgeInsets(
                top: AppTheme.Space.s1, leading: AppTheme.Layout.pageMargin,
                bottom: AppTheme.Space.s1, trailing: AppTheme.Layout.pageMargin)
        )
        .listRowBackground(AppTheme.Palette.background)
        .listRowSeparatorTint(AppTheme.Palette.border)
        #endif
    }

    func nightShiftRow() -> some View {
        listRowBackground(AppTheme.Palette.surface)
    }
}

struct NightShiftSectionHeader: View {
    let title: LocalizedStringKey

    var body: some View {
        Text(title, bundle: .module)
            .font(AppTheme.Typography.smallStrong)
            .foregroundStyle(AppTheme.Palette.textSecondary)
            .textCase(nil)
    }
}

struct NightShiftDivider: View {
    var body: some View {
        Rectangle()
            .fill(AppTheme.Palette.border)
            .frame(height: AppTheme.Layout.hairline)
    }
}
