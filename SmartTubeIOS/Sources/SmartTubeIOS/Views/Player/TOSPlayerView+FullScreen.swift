#if os(iOS)
import SmartTubeIOSCore
import SwiftUI

enum TOSFullScreenLayout {
    static let buttonMargin: CGFloat = AppTheme.Space.s2
    static let minimumSideWidth: CGFloat = AppTheme.Layout.minimumTouchTarget + 2 * buttonMargin
    private static let videoAspectRatio: CGFloat = 16.0 / 9.0

    static func sideWidth(in screen: CGSize) -> CGFloat {
        max((screen.width - screen.height * videoAspectRatio) / 2, minimumSideWidth)
    }
}

extension TOSPlayerView {
    // On iPad the system can refuse a rotation request, so the landscape player must keep a button that closes it.
    private var canRotateToPortrait: Bool { verticalSizeClass == .compact }

    func videoSideWidth(in geo: GeometryProxy) -> CGFloat {
        guard !usesControlStrip else { return 0 }
        return TOSFullScreenLayout.sideWidth(in: screenSize(in: geo))
    }

    private func screenSize(in geo: GeometryProxy) -> CGSize {
        let insets = geo.safeAreaInsets
        return CGSize(
            width: geo.size.width + insets.leading + insets.trailing,
            height: geo.size.height + insets.top + insets.bottom)
    }

    func enterFullScreen() {
        isLandscapeLocked = true
        showControls()
    }

    private func exitFullScreen() {
        isLandscapeLocked = false
        OrientationManager.shared.leaveLandscape()
    }

    // YouTube does not allow controls in front of its player, so in landscape all controls are beside the video.
    func fullScreenSideControls(vm: TOSPlayerViewModel, sideWidth: CGFloat) -> some View {
        HStack(spacing: 0) {
            sideColumn(width: sideWidth) {
                if canRotateToPortrait { exitFullScreenButton } else { closePlayerButton }
            } bottom: {
                sideButton(
                    symbol: PortraitControlStripLayout.seekBackSymbol(seconds: store.settings.seekBackSeconds),
                    label: Text("Seek back \(store.settings.seekBackSeconds) seconds", bundle: .module),
                    identifier: AccessibilityID.PlayerStrip.tos.seekBack
                ) { vm.seekRelative(-Double(store.settings.seekBackSeconds)) }
            }
            .opacity(controlsVisible ? 1 : 0)
            .allowsHitTesting(controlsVisible)
            Spacer(minLength: 0)
            sideColumn(width: sideWidth) {
                moreButton(vm: vm)
                    .opacity(controlsVisible ? 1 : 0)
                    .allowsHitTesting(controlsVisible)
            } bottom: {
                segmentButton(vm: vm)
                sideButton(
                    symbol: PortraitControlStripLayout.seekForwardSymbol(seconds: store.settings.seekForwardSeconds),
                    label: Text("Seek forward \(store.settings.seekForwardSeconds) seconds", bundle: .module),
                    identifier: AccessibilityID.PlayerStrip.tos.seekForward
                ) { vm.seekRelative(Double(store.settings.seekForwardSeconds)) }
                .opacity(controlsVisible ? 1 : 0)
                .allowsHitTesting(controlsVisible)
            }
        }
        .ignoresSafeArea()
        .dynamicTypeSize(...PortraitControlStripLayout.maximumTypeSize)
    }

    private func sideColumn<Top: View, Bottom: View>(
        width: CGFloat, @ViewBuilder top: () -> Top, @ViewBuilder bottom: () -> Bottom
    ) -> some View {
        VStack(spacing: AppTheme.Space.s2) {
            top()
            Spacer(minLength: 0)
            bottom()
        }
        .padding(.vertical, AppTheme.Space.s5)
        .padding(.horizontal, TOSFullScreenLayout.buttonMargin)
        .frame(width: width)
    }

    private var exitFullScreenButton: some View {
        sideButton(
            symbol: AppSymbol.exitFullScreen, label: Text("Exit full screen", bundle: .module),
            identifier: AccessibilityID.TOSPlayer.exitFullScreenButton, action: exitFullScreen)
    }

    private var closePlayerButton: some View {
        sideButton(
            symbol: AppSymbol.chevronDown, label: Text("Back", bundle: .module),
            identifier: AccessibilityID.PlayerStrip.tos.back
        ) { tosState.minimize() }
    }

    @ViewBuilder private func segmentButton(vm: TOSPlayerViewModel) -> some View {
        if let segment = vm.currentToastSegment {
            compactSkipButton(for: segment, vm: vm)
        } else if let segment = vm.recentAutoSkip {
            sideButton(
                symbol: AppSymbol.undo,
                label: Text("\(skippedLabel(for: segment.category)) — Undo", bundle: .module),
                identifier: AccessibilityID.TOSPlayer.undoAutoSkipToast
            ) { vm.undoAutoSkip() }
        }
    }

    private func sideButton(
        symbol: String, label: Text, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            PlayerSideButtonLabel(symbol: symbol)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(identifier)
    }
}

struct PlayerSideButtonLabel: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(AppTheme.Typography.bodyStrong)
            .foregroundStyle(AppTheme.Palette.text)
            .frame(width: AppTheme.Layout.minimumTouchTarget, height: AppTheme.Layout.minimumTouchTarget)
            .background(AppTheme.Palette.raised, in: Circle())
            .contentShape(Circle())
    }
}
#endif
