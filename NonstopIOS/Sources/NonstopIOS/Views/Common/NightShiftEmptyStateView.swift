import SwiftUI

struct NightShiftEmptyStateView: View {
    private let symbol: String
    private let title: LocalizedStringKey
    private let subtitle: Text?
    private let actionTitle: LocalizedStringKey?
    private let actionIdentifier: String
    private let action: (() -> Void)?

    init(
        symbol: String, title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil,
        actionTitle: LocalizedStringKey? = nil, actionIdentifier: String = "", action: (() -> Void)? = nil
    ) {
        self.init(
            symbol: symbol, title: title, subtitleText: subtitle.map { Text($0, bundle: .module) },
            actionTitle: actionTitle, actionIdentifier: actionIdentifier, action: action)
    }

    init(
        symbol: String, title: LocalizedStringKey, verbatimSubtitle: String,
        actionTitle: LocalizedStringKey? = nil, actionIdentifier: String = "", action: (() -> Void)? = nil
    ) {
        let subtitle = Text(verbatim: verbatimSubtitle)  // verbatim: server or error text, not a catalog key
        self.init(
            symbol: symbol, title: title, subtitleText: subtitle,
            actionTitle: actionTitle, actionIdentifier: actionIdentifier, action: action)
    }

    private init(
        symbol: String, title: LocalizedStringKey, subtitleText: Text?, actionTitle: LocalizedStringKey?,
        actionIdentifier: String, action: (() -> Void)?
    ) {
        self.symbol = symbol
        self.title = title
        self.subtitle = subtitleText
        self.actionTitle = actionTitle
        self.actionIdentifier = actionIdentifier
        self.action = action
    }

    var body: some View {
        VStack(spacing: AppTheme.Space.s4) {
            Image(systemName: symbol)
                .font(AppTheme.Typography.h1)
                .foregroundStyle(AppTheme.Palette.textMuted)
            Text(title, bundle: .module)
                .font(AppTheme.Typography.bodyStrong)
                .foregroundStyle(AppTheme.Palette.textSecondary)
                .multilineTextAlignment(.center)
            if let subtitle {
                subtitle
                    .font(AppTheme.Typography.small)
                    .foregroundStyle(AppTheme.Palette.textSecondary)
                    .multilineTextAlignment(.center)
            }
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle, bundle: .module)
                }
                .buttonStyle(.primaryAction)
                .accessibilityIdentifier(actionIdentifier)
            }
        }
        .padding(.horizontal, AppTheme.Layout.pageMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
