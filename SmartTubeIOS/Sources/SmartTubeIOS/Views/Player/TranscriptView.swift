import SmartTubeIOSCore
import SwiftUI

struct TranscriptView: View {
    let cues: [CaptionCue]
    let currentTime: TimeInterval
    let isLoading: Bool
    let onSeek: (TimeInterval) -> Void

    @State private var followsPlayback = true

    private var activeIndex: Int? {
        TranscriptIndex.activeCueIndex(cues: cues, time: currentTime)
    }

    var body: some View {
        Group {
            if isLoading {
                ProgressView("Loading transcript…")
            } else if cues.isEmpty {
                ContentUnavailableView(
                    "No Transcript",
                    systemImage: AppSymbol.transcript,
                    description: Text("No captions could be loaded for this video.")
                )
            } else {
                cueList
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var cueList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: AppTheme.Space.s1) {
                    ForEach(cues.indices, id: \.self) { index in
                        row(at: index).id(index)
                    }
                }
                .padding(AppTheme.Space.s2)
            }
            .onAppear {
                followsPlayback = true
                scrollToActiveCue(proxy)
            }
            .onChange(of: activeIndex) {
                guard followsPlayback else { return }
                withAnimation { scrollToActiveCue(proxy) }
            }
            #if !os(tvOS)
            .simultaneousGesture(DragGesture().onChanged { _ in followsPlayback = false })
            .overlay(alignment: .bottom) {
                if !followsPlayback {
                    followButton {
                        followsPlayback = true
                        withAnimation { scrollToActiveCue(proxy) }
                    }
                }
            }
            #endif
        }
    }

    private func scrollToActiveCue(_ proxy: ScrollViewProxy) {
        guard let activeIndex else { return }
        proxy.scrollTo(activeIndex, anchor: .center)
    }

    private func row(at index: Int) -> some View {
        let cue = cues[index]
        let isActive = index == activeIndex
        return Button {
            followsPlayback = true
            onSeek(cue.startTime)
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: AppTheme.Space.s3) {
                timestamp(cue.startTime)
                    .foregroundStyle(isActive ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                Text(cue.text.replacingOccurrences(of: "\n", with: " "))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.body)
            .padding(.horizontal, AppTheme.Space.s3)
            .padding(.vertical, AppTheme.Space.s2)
            .background(
                isActive ? AnyShapeStyle(.tint.opacity(0.22)) : AnyShapeStyle(.clear),
                in: RoundedRectangle(cornerRadius: AppTheme.Radius.medium)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isActive ? .isSelected : [])
        .accessibilityIdentifier(AccessibilityID.Transcript.row(index))
    }

    private func timestamp(_ time: TimeInterval) -> some View {
        Text(formatDuration(cues.last?.startTime ?? time))
            .monospacedDigit()
            .hidden()
            .overlay(alignment: .trailing) {
                Text(formatDuration(time))
                    .monospacedDigit()
                    .fixedSize()
            }
    }

    private func followButton(action: @escaping () -> Void) -> some View {
        Button("Follow Playback", action: action)
            .font(.subheadline.weight(.semibold))
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .padding(.bottom, AppTheme.Space.s3)
            .accessibilityIdentifier(AccessibilityID.Transcript.followButton)
    }
}
