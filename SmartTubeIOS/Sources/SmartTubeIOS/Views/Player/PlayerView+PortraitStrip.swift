#if os(iOS)
import SmartTubeIOSCore
import SwiftUI

extension PlayerView {
    var portraitControlStrip: some View {
        PortraitControlStrip(
            identifiers: .standard,
            seekBackSeconds: store.settings.seekBackSeconds,
            seekForwardSeconds: store.settings.seekForwardSeconds,
            hasPrevious: vm.hasPrevious && !vm.isLoading,
            hasNext: vm.hasNext,
            onBack: { leaveWatchPage() },
            onPrevious: { vm.playPrevious() },
            onSeekBack: { vm.seekRelative(seconds: -Double(store.settings.seekBackSeconds)) },
            onSeekForward: { vm.seekRelative(seconds: Double(store.settings.seekForwardSeconds)) },
            onNext: { vm.playNext() },
            onFullScreen: { enterFullScreen() },
            trailing: {
                stripMoreButton
            }
        )
        .accessibilityHidden(presentedStripSheet.wrappedValue != nil)
    }

    private func enterFullScreen() {
        isLandscapeLocked = true
        vm.showControls()
    }

    private func leaveWatchPage() {
        if store.settings.miniPlayerEnabled {
            playerState.minimize()
        } else {
            playerState.stop()
        }
    }

    private var stripMoreButton: some View {
        Button {
            showMoreMenu = true
        } label: {
            PortraitStripMoreLabel()
        }
        .accessibilityIdentifier(AccessibilityID.PlayerStrip.standard.more)
        .accessibilityLabel(Text("More", bundle: .module))
    }
}
#endif
