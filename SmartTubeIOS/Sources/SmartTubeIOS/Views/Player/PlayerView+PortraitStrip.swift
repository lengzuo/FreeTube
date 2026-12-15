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
            trailing: {
                stripSpeedMenu
                stripMoreButton
            }
        )
    }

    private func leaveWatchPage() {
        if store.settings.miniPlayerEnabled {
            playerState.minimize()
        } else {
            playerState.stop()
        }
    }

    private var stripSpeedMenu: some View {
        Menu {
            ForEach(AppSettings.availableSpeeds, id: \.self) { speed in
                Button {
                    store.settings.playbackSpeed = speed
                    vm.setPlaybackSpeed(speed)
                } label: {
                    if abs(store.settings.playbackSpeed - speed) < 0.01 {
                        Label {
                            PortraitStripSpeedLabel.title(for: speed)
                        } icon: {
                            Image(systemName: AppSymbol.checkmark)
                        }
                    } else {
                        PortraitStripSpeedLabel.title(for: speed)
                    }
                }
            }
        } label: {
            PortraitStripSpeedLabel(speed: store.settings.playbackSpeed)
        }
        .menuStyle(.borderlessButton)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityIdentifier(AccessibilityID.PlayerStrip.standard.speed)
        .accessibilityLabel(Text("Playback speed", bundle: .module))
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
