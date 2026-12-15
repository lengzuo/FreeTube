#if os(iOS)
import SwiftUI
import WebKit
import SmartTubeIOSCore

// MARK: - TOSMiniPlayerView

struct TOSMiniPlayerView: View {
    @Environment(TOSPlayerStateStore.self) private var tosState

    private var isPlaying: Bool {
        tosState.vm?.playerState == .playing || tosState.vm?.playerState == .buffering
    }

    var body: some View {
        MiniPlayerCapsule(
            title: tosState.currentVideo?.title ?? "",
            detail: .channel(tosState.currentVideo?.channelTitle ?? ""),
            isPlaying: isPlaying,
            progress: MiniPlayerCapsuleMetrics.progressFraction(
                currentTime: tosState.vm?.currentTime ?? 0, duration: tosState.vm?.duration ?? 0),
            ids: MiniPlayerCapsuleIDs(
                bar: "tosPlayer.miniPlayerBar",
                title: "tosPlayer.miniPlayer.titleLabel",
                playPause: "tosPlayer.miniPlayer.playPauseButton",
                close: "tosPlayer.miniPlayer.closeButton"),
            onTogglePlayPause: { if isPlaying { tosState.vm?.pause() } else { tosState.vm?.play() } },
            onExpand: { tosState.expand() },
            onClose: { tosState.stop() },
            artwork: { artwork })
    }

    @ViewBuilder
    private var artwork: some View {
        if let webView = tosState.vm?.webView {
            TOSMiniPlayerLayerView(webView: webView)
        } else if let thumbnailURL = tosState.currentVideo?.thumbnailURL {
            AsyncImage(url: thumbnailURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                default:
                    AppTheme.Palette.raised
                }
            }
        } else {
            AppTheme.Palette.surface
        }
    }
}

// MARK: - TOSMiniPlayerLayerView

/// UIViewRepresentable that hosts the TOS player's WKWebView as a live thumbnail.
/// UIView.addSubview transplants the webView from the full-screen
/// YouTubeWebPlayerView's container automatically — no explicit removeFromSuperview
/// needed. Keeping the webView attached to the window keeps the embedded YouTube
/// <video> element's document.visibilityState == 'visible', so playback continues
/// while minimized. Mirrors MiniPlayerLayerView's transplant pattern for AVPlayer.
private struct TOSMiniPlayerLayerView: UIViewRepresentable {
    let webView: WKWebView

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.backgroundColor = .black
        container.clipsToBounds = true
        attach(to: container)
        return container
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if webView.superview !== uiView {
            attach(to: uiView)
        }
    }

    private func attach(to container: UIView) {
        // Disable interaction so taps fall through to the SwiftUI buttons
        // (expand / play-pause / close) overlaying this view, rather than being
        // captured by YouTube's native player controls inside the WKWebView.
        webView.isUserInteractionEnabled = false
        webView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: container.topAnchor),
            webView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
        ])
    }
}
#endif  // os(iOS)
