#if os(iOS)
import SwiftUI
import AVFoundation
import UIKit
import SmartTubeIOSCore

// MARK: - MiniPlayerView

struct MiniPlayerView: View {
    @Environment(PlayerStateStore.self) private var playerState

    var body: some View {
        MiniPlayerCapsule(
            title: playerState.playingVideo?.title ?? "",
            detail: MiniPlayerDetail(
                captionText: playerState.vm.currentCaptionCue?.text,
                channelTitle: playerState.playingVideo?.channelTitle ?? ""),
            isPlaying: playerState.vm.isPlaying,
            progress: MiniPlayerCapsuleMetrics.progressFraction(
                currentTime: playerState.vm.currentTime, duration: playerState.vm.duration),
            ids: MiniPlayerCapsuleIDs(
                bar: "miniPlayer.bar",
                title: "miniPlayer.titleLabel",
                playPause: "miniPlayer.playPauseButton",
                close: "miniPlayer.closeButton"),
            onTogglePlayPause: { playerState.vm.togglePlayPause() },
            onExpand: { playerState.expand() },
            onClose: { playerState.stop() },
            artwork: { MiniPlayerLayerView(hostView: playerState.playerHostView) })
    }
}

// MARK: - MiniPlayerLayerView

/// UIViewRepresentable that embeds PersistentPlayerHostView as a subview.
/// UIView.addSubview transplants the hostView from the full-screen context
/// automatically — no explicit removeFromSuperview needed.
private struct MiniPlayerLayerView: UIViewRepresentable {
    let hostView: PersistentPlayerHostView

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.backgroundColor = .black
        hostView.videoGravity = .resizeAspectFill
        hostView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(hostView)
        NSLayoutConstraint.activate([
            hostView.topAnchor.constraint(equalTo: container.topAnchor),
            hostView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            hostView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            hostView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
        ])
        return container
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}
#endif
