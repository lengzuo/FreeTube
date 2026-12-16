#if os(iOS)
import SmartTubeIOSCore
import SwiftUI

extension TOSPlayerView {
    func moreButton(vm: TOSPlayerViewModel) -> some View {
        Button {
            menuPanel = .more
        } label: {
            if usesControlStrip {
                PortraitStripMoreLabel()
            } else {
                PlayerSideButtonLabel(symbol: AppSymbol.more)
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(AccessibilityID.PlayerStrip.tos.more)
        .accessibilityLabel(Text("More", bundle: .module))
    }

    func morePanel(vm: TOSPlayerViewModel) -> some View {
        PlayerPanel(title: Text("More", bundle: .module), onDismiss: closePanel) {
            if authService.isSignedIn { likeRows(vm: vm) }
            PlayerPanelRow(
                title: Text("Playback speed", bundle: .module), symbol: AppSymbol.speed,
                value: Text(verbatim: PlaybackSpeedText.compact(store.settings.playbackSpeed)),  // verbatim: number
                identifier: AccessibilityID.TOSMoreMenu.speedRow
            ) { menuPanel = .speed }
            PlayerPanelRow(
                title: Text("Sleep Timer", bundle: .module), symbol: AppSymbol.sleepTimer,
                value: sleepTimerValue(vm.sleepTimerMinutes), identifier: AccessibilityID.TOSMoreMenu.sleepTimerRow
            ) { menuPanel = .sleepTimer }
            PlayerPanelRow(
                title: Text("Audio-Only", bundle: .module), symbol: AppSymbol.audioOnly,
                identifier: AccessibilityID.TOSMoreMenu.audioOnlyRow
            ) { playerRouter.reopenCurrentTOSVideoAsAudioOnly(api: vm.api) }
            PlayerPanelRow(
                title: Text("Loop", bundle: .module), symbol: AppSymbol.loop,
                isSelected: store.settings.loopEnabled, identifier: AccessibilityID.TOSMoreMenu.loopRow
            ) { store.settings.loopEnabled.toggle() }
            if !vm.chapters.isEmpty {
                PlayerPanelRow(
                    title: Text("Chapters", bundle: .module), symbol: AppSymbol.chapters,
                    identifier: AccessibilityID.TOSMoreMenu.chaptersRow
                ) { menuPanel = .chapters }
            }
            PlayerPanelRow(
                title: Text("Comments", bundle: .module), symbol: AppSymbol.comments,
                identifier: AccessibilityID.TOSMoreMenu.commentsRow
            ) {
                vm.loadComments()
                menuPanel = .comments
            }
            shareRow
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(AccessibilityID.TOSMoreMenu.panel)
    }

    func speedPanel(vm: TOSPlayerViewModel) -> some View {
        PlayerPanel(title: Text("Playback speed", bundle: .module), onDismiss: closePanel) {
            ForEach(AppSettings.availableSpeeds, id: \.self) { speed in
                PlayerPanelRow(
                    title: PlaybackSpeedText.title(for: speed),
                    isSelected: abs(store.settings.playbackSpeed - speed) < 0.01,
                    identifier: AccessibilityID.TOSMoreMenu.speedOption(speed)
                ) {
                    store.settings.playbackSpeed = speed
                    vm.setPlaybackRate(speed)
                    closePanel()
                }
            }
        }
    }

    func sleepTimerPanel(vm: TOSPlayerViewModel) -> some View {
        PlayerPanel(title: Text("Sleep Timer", bundle: .module), onDismiss: closePanel) {
            ForEach([nil] + PlaybackViewModel.sleepTimerOptions.map(Optional.some), id: \.self) { minutes in
                PlayerPanelRow(
                    title: sleepTimerValue(minutes), isSelected: vm.sleepTimerMinutes == minutes,
                    identifier: AccessibilityID.TOSMoreMenu.sleepTimerOption(minutes)
                ) {
                    vm.setSleepTimer(minutes: minutes)
                    closePanel()
                }
            }
        }
    }

    private func closePanel() {
        menuPanel = nil
    }

    private func sleepTimerValue(_ minutes: Int?) -> Text {
        minutes.map { Text("\($0) min", bundle: .module) } ?? Text("Off", bundle: .module)
    }

    @ViewBuilder private func likeRows(vm: TOSPlayerViewModel) -> some View {
        let isLiked = vm.likeStatus == .like
        let isDisliked = vm.likeStatus == .dislike
        PlayerPanelRow(
            title: isLiked ? Text("Liked", bundle: .module) : Text("Like", bundle: .module),
            symbol: isLiked ? AppSymbol.thumbsUpFill : AppSymbol.thumbsUp, isSelected: isLiked,
            identifier: AccessibilityID.TOSMoreMenu.likeRow
        ) { vm.like() }
        PlayerPanelRow(
            title: isDisliked ? Text("Disliked", bundle: .module) : Text("Dislike", bundle: .module),
            symbol: isDisliked ? AppSymbol.thumbsDownFill : AppSymbol.thumbsDown, isSelected: isDisliked,
            identifier: AccessibilityID.TOSMoreMenu.dislikeRow
        ) { vm.dislike() }
    }

    @ViewBuilder private var shareRow: some View {
        if let url = video.shareURL {
            ShareLink(item: url) {
                PlayerPanelRowLabel(title: Text("Share", bundle: .module), symbol: AppSymbol.share)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(AccessibilityID.TOSMoreMenu.shareRow)
        }
    }
}
#endif
