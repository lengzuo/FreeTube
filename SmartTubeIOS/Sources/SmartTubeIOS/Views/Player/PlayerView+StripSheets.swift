import SmartTubeIOSCore
import SwiftUI

#if os(iOS)
import UIKit
#endif

private struct PlayerShowsQuickAccessRowKey: EnvironmentKey {
    static let defaultValue = true
}

extension EnvironmentValues {
    var playerShowsQuickAccessRow: Bool {
        get { self[PlayerShowsQuickAccessRowKey.self] }
        set { self[PlayerShowsQuickAccessRowKey.self] = newValue }
    }
}

#if !os(tvOS)
extension PlayerControlsOverlay {
    @ViewBuilder var fittingQuickAccessRow: some View {
        if showsQuickAccessRow {
            quickAccessButtonRow
        }
    }

    var audioTrackLabel: String {
        vm.selectedAudioTrack.map { $0.languageCode } ?? String(localized: "Auto", bundle: .module)
    }

    var sleepTimerLabel: String {
        vm.sleepTimerMinutes.map { String(localized: "\($0) min", bundle: .module) }
            ?? String(localized: "Off", bundle: .module)
    }
}
#endif

#if os(iOS)
enum PlayerStripSheet: CaseIterable, Identifiable {
    case moreMenu, speed, quality, captions, audioTrack, sleepTimer, description, comments, transcript

    var id: Self { self }
}

extension PlayerView {
    @ViewBuilder func fittedControlsOverlay(size: CGSize, safeAreaInsets: EdgeInsets) -> some View {
        if usesControlStrip {
            ViewThatFits(in: .vertical) {
                makeControlsOverlay(size: size, safeAreaInsets: safeAreaInsets)
                makeControlsOverlay(size: size, safeAreaInsets: safeAreaInsets)
                    .environment(\.playerShowsQuickAccessRow, false)
            }
            .frame(width: size.width, height: size.height, alignment: .bottom)
            .clipped()
            .dynamicTypeSize(...PortraitControlStripLayout.maximumTypeSize)
        } else {
            makeControlsOverlay(size: size, safeAreaInsets: safeAreaInsets)
        }
    }

    var stripSheetHost: some View {
        Color.clear
            .allowsHitTesting(false)
            .sheet(item: presentedStripSheet) { sheet in
                stripSheetContent(sheet)
            }
            .task { await openSleepTimerPickerForUITesting() }
    }

    private var presentedStripSheet: Binding<PlayerStripSheet?> {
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
        }
    }

    @ViewBuilder private func stripSheetContent(_ sheet: PlayerStripSheet) -> some View {
        switch sheet {
        case .moreMenu:
            moreMenuSheet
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
            pickerSheet(sleepTimerPickerPanel, identifier: AccessibilityID.Player.sleepTimerPicker)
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
                .padding(.top, AppTheme.Space.s3)
                .playerStripSheetStyle()
                .presentationBackgroundInteraction(.enabled(upThrough: .medium))
        }
    }

    private var moreMenuSheet: some View {
        ScrollView {
            moreMenuItems
                .onGeometryChange(for: CGFloat.self) {
                    $0.size.height
                } action: { height in
                    moreMenuSheetDetent = height > UIScreen.main.bounds.height / 2 ? .large : .medium
                }
        }
        .accessibilityIdentifier(AccessibilityID.Player.moreMenuScrollView)
        .frame(maxWidth: moreMenuPortraitWidth)
        .frame(maxWidth: .infinity)
        .padding(.top, AppTheme.Space.s3)
        .playerStripSheetStyle(detent: $moreMenuSheetDetent)
    }

    private func pickerSheet(_ panel: some View, identifier: String) -> some View {
        panel
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(identifier)
            .padding(.top, AppTheme.Space.s3)
            .frame(maxHeight: .infinity, alignment: .top)
            .playerStripSheetStyle()
    }

    private func openSleepTimerPickerForUITesting() async {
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
