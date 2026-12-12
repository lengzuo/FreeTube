#if !os(tvOS)
import SmartTubeIOSCore
import SwiftUI

extension PlayerView {

    var playerStage: some View {
        TranscriptSplitLayout(isPanelPresented: showTranscript) { isCompact in
            playerContentView(isCompact: isCompact)
        } panel: {
            transcriptPanel
        }
        .background(Color.black.ignoresSafeArea())
        .overlay { ZStack { overlayStack } }
    }

    private var isTranscriptLoading: Bool {
        vm.captionsManager.isLoadingCues || (vm.isLoading && vm.availableCaptions.isEmpty)
    }

    private var transcriptPanel: some View {
        VStack(spacing: 0) {
            transcriptHeader
            Divider().ignoresSafeArea(edges: .horizontal)
            TranscriptView(
                cues: vm.captionsManager.transcriptCues,
                currentTime: vm.currentTime,
                isLoading: isTranscriptLoading,
                onSeek: { vm.seek(to: $0) }
            )
        }
        .background(Color(white: 0.09).ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(AccessibilityID.Transcript.panel)
        .onChange(of: vm.availableCaptions, initial: true) {
            vm.captionsManager.selectTranscriptCaption(
                preferredLanguage: store.settings.preferredCaptionLanguage,
                currentTime: vm.currentTime
            )
        }
        .onDisappear { vm.captionsManager.endTranscriptSelection() }
    }

    private var transcriptHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Transcript")
                    .font(.headline)
                if let track = vm.selectedCaption {
                    Text(track.name)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button {
                showTranscript = false
            } label: {
                Image(systemName: AppSymbol.xmarkCircle)
                    .font(.title2)
                    .foregroundStyle(.secondary)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close transcript")
            .accessibilityIdentifier(AccessibilityID.Transcript.closeButton)
        }
        .padding(.leading, 20)
        .padding(.trailing, 8)
        .padding(.vertical, 4)
    }
}
#endif
