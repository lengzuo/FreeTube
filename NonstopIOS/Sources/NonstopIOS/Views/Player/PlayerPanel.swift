#if os(iOS)
import SwiftUI

struct PlayerPanel<Rows: View>: View {
    let title: Text
    let onDismiss: () -> Void
    @ViewBuilder let rows: Rows

    var body: some View {
        VStack(spacing: 0) {
            PlayerStripSheetHeader(title: title, onDismiss: onDismiss)
            Divider()
            ScrollView {
                VStack(spacing: 0) { rows }
            }
        }
    }
}

struct PlayerPanelRow: View {
    let title: Text
    var symbol: String?
    var value: Text?
    var isSelected = false
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            PlayerPanelRowLabel(title: title, symbol: symbol, value: value, isSelected: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }
}

struct PlayerPanelRowLabel: View {
    let title: Text
    var symbol: String?
    var value: Text?
    var isSelected = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: AppTheme.Space.s3) {
                if let symbol {
                    Image(systemName: symbol)
                        .frame(width: AppTheme.Space.s5)
                }
                title
                Spacer(minLength: AppTheme.Space.s3)
                value?.foregroundStyle(AppTheme.Palette.textSecondary)
                if isSelected {
                    Image(systemName: AppSymbol.checkmark)
                        .foregroundStyle(AppTheme.Palette.accent)
                }
            }
            .padding(AppTheme.Layout.pageMargin)
            Divider()
        }
        .font(AppTheme.Typography.body)
        .foregroundStyle(AppTheme.Palette.text)
        .contentShape(Rectangle())
    }
}

struct PlayerPanelLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: AppTheme.Space.s3) {
            configuration.icon
                .frame(width: AppTheme.Space.s5)
            configuration.title
        }
    }
}

private let playerPanelRadius = AppTheme.Radius.large

private struct PlayerPanelBelowVideo<Panel: View>: ViewModifier {
    let isPresented: Bool
    let onDismiss: () -> Void
    @ViewBuilder let panel: () -> Panel

    @Environment(\.playerPanelArea) private var area
    @State private var dragOffset: CGFloat = 0

    private let dismissDragDistance: CGFloat = 100

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            ZStack(alignment: .top) {
                if isPresented {
                    presentedPanel
                        .offset(y: dragOffset)
                        .transition(.move(edge: .bottom))
                }
            }
            .frame(height: area.height, alignment: .top)
            .clipped()
            .padding(.top, area.top)
            .animation(.easeOut(duration: 0.25), value: isPresented)
        }
    }

    private var presentedPanel: some View {
        VStack(spacing: 0) {
            dragHandle
            panel()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .playerPanelStyle()
        .safeAreaPadding(.bottom, area.bottomInset)
        .frame(height: area.height)
        .background(AppTheme.Palette.surface)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: playerPanelRadius, topTrailingRadius: playerPanelRadius))
        .accessibilityAction(.escape, onDismiss)
        .onDisappear { dragOffset = 0 }
    }

    private var dragHandle: some View {
        Capsule()
            .fill(AppTheme.Palette.textSecondary)
            .frame(width: AppTheme.Space.s7, height: AppTheme.Space.s1)
            .frame(maxWidth: .infinity)
            .frame(height: AppTheme.Space.s5)
            .contentShape(Rectangle())
            .gesture(dismissDrag)
            .accessibilityHidden(true)
    }

    private var dismissDrag: some Gesture {
        DragGesture(coordinateSpace: .global)
            .onChanged { dragOffset = max($0.translation.height, 0) }
            .onEnded { drag in
                if drag.predictedEndTranslation.height > dismissDragDistance {
                    onDismiss()
                } else {
                    withAnimation(.easeOut(duration: 0.2)) { dragOffset = 0 }
                }
            }
    }
}

extension View {
    func playerPanelBelowVideo<Panel: View>(
        isPresented: Bool, onDismiss: @escaping () -> Void, @ViewBuilder panel: @escaping () -> Panel
    ) -> some View {
        modifier(PlayerPanelBelowVideo(isPresented: isPresented, onDismiss: onDismiss, panel: panel))
    }

    func playerSidePanelStyle() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, AppTheme.Space.s2)
            .playerPanelStyle()
            .background(AppTheme.Palette.surface.ignoresSafeArea())
            .mask {
                UnevenRoundedRectangle(topLeadingRadius: playerPanelRadius, bottomLeadingRadius: playerPanelRadius)
                    .ignoresSafeArea()
            }
    }

    fileprivate func playerPanelStyle() -> some View {
        foregroundStyle(AppTheme.Palette.text)
            .tint(AppTheme.Palette.accent)
            .environment(\.colorScheme, .dark)
    }
}
#endif
