import SmartTubeIOSCore
import SwiftUI

#if os(iOS)
import UIKit
#endif

#if os(iOS)
enum PlayerStripSheet: CaseIterable {
    case moreMenu, speed, quality, captions, audioTrack, sleepTimer, description, comments, transcript, captionStyle
}

extension PlayerView {
    @ViewBuilder func fittedControlsOverlay(size: CGSize, safeAreaInsets: EdgeInsets) -> some View {
        if usesControlStrip {
            makeControlsOverlay(size: size, safeAreaInsets: safeAreaInsets)
                .frame(width: size.width, height: size.height)
                .clipped()
                .dynamicTypeSize(...PortraitControlStripLayout.maximumTypeSize)
        } else {
            makeControlsOverlay(size: size, safeAreaInsets: safeAreaInsets)
        }
    }

    var panelBelowVideo: some View {
        presentedStripSheet.wrappedValue.map { panelContent($0) }
    }

    var presentedStripSheet: Binding<PlayerStripSheet?> {
        Binding(
            get: { PlayerStripSheet.allCases.first { isPresented($0).wrappedValue } },
            set: { selected in
                for sheet in PlayerStripSheet.allCases {
                    isPresented(sheet).wrappedValue = sheet == selected
                }
            }
        )
    }

    private func isPresented(_ sheet: PlayerStripSheet) -> Binding<Bool> {
        switch sheet {
        case .moreMenu: $showMoreMenu
        case .speed: $showSpeedPicker
        case .quality: $showQualityPicker
        case .captions: $showCaptionPicker
        case .audioTrack: $showAudioTrackPicker
        case .sleepTimer: $showSleepTimerPicker
        case .description: $showDescriptionSheet
        case .comments: $showCommentsSheet
        case .transcript: $showTranscript
        case .captionStyle: $showCaptionStyle
        }
    }

    var sidePanel: some View {
        presentedStripSheet.wrappedValue.map { panelContent($0).playerSidePanelStyle() }
    }

    @ViewBuilder private func panelContent(_ sheet: PlayerStripSheet) -> some View {
        switch sheet {
        case .moreMenu:
            morePanel
        case .speed:
            pickerSheet(speedPickerPanel, identifier: AccessibilityID.Player.speedPicker)
        case .quality:
            pickerSheet(qualityPickerPanel, identifier: AccessibilityID.Player.qualityPicker)
                .task { await vm.prefetchAllQualityTracks() }
        case .captions:
            pickerSheet(captionPickerPanel, identifier: AccessibilityID.Player.captionPicker)
        case .audioTrack:
            pickerSheet(audioTrackPickerPanel, identifier: AccessibilityID.Player.audioTrackPicker)
        case .sleepTimer:
            pickerSheet(ScrollView { sleepTimerPickerPanel }, identifier: AccessibilityID.Player.sleepTimerPicker)
        case .description:
            pickerSheet(descriptionPanel, identifier: AccessibilityID.Player.descriptionSheet)
        case .comments:
            PlayerCommentsSheet(
                comments: vm.comments.comments,
                isLoading: vm.comments.isLoading,
                accessibilityId: AccessibilityID.Player.commentsSheet,
                onDismiss: { showCommentsSheet = false }
            )
        case .transcript:
            transcriptPanel
        case .captionStyle:
            CaptionStylePanel(
                textSize: Binding(
                    get: { store.settings.captionTextSize ?? .deviceDefault },
                    set: { store.settings.captionTextSize = $0 }),
                background: Binding(
                    get: { store.settings.captionBackground }, set: { store.settings.captionBackground = $0 }),
                onDismiss: { showCaptionStyle = false }
            )
        }
    }

    private var morePanel: some View {
        PlayerPanel(
            title: Text("More", bundle: .module),
            onDismiss: { showMoreMenu = false },
            rows: { moreMenuItems }
        )
        .labelStyle(PlayerPanelLabelStyle())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(AccessibilityID.Player.morePanel)
    }

    private func pickerSheet(_ panel: some View, identifier: String) -> some View {
        panel
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(identifier)
    }

    func openSleepTimerPickerForUITesting() async {
        guard ProcessInfo.processInfo.arguments.contains("--uitesting-open-sleep-timer-picker") else { return }
        try? await Task.sleep(for: .milliseconds(600))
        showSleepTimerPicker = true
    }
}

extension View {
    func playerVideoSurfaceAccessibility(onActivate: @escaping () -> Void) -> some View {
        accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Video", bundle: .module))
            .accessibilityIdentifier(AccessibilityID.Player.videoSurface)
            .accessibilityAction(.default, onActivate)
    }
}
#else
extension PlayerView {
    func fittedControlsOverlay(size: CGSize, safeAreaInsets: EdgeInsets) -> some View {
        makeControlsOverlay(size: size, safeAreaInsets: safeAreaInsets)
    }
}
#endif
