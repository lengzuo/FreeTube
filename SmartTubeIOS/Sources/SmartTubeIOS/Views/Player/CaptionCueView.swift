import SwiftUI

// MARK: - CaptionCueView
//
// Renders the active caption cue over the video.
// Positioned at the bottom of the player just above the progress bar.
// YouTube-style: semi-transparent black pill background, white semibold text.

public struct CaptionCueView: View {
    public let text: String

    private var font: Font {
        #if os(tvOS)
        .headline
        #else
        .title3.weight(.semibold)
        #endif
    }

    private var textHorizontalPadding: CGFloat {
        #if os(tvOS)
        AppTheme.Space.s4
        #else
        AppTheme.Space.s3
        #endif
    }

    private var textVerticalPadding: CGFloat {
        #if os(tvOS)
        AppTheme.Space.s3
        #else
        AppTheme.Space.s1
        #endif
    }

    private var screenHorizontalPadding: CGFloat {
        #if os(tvOS)
        AppTheme.Space.s11
        #else
        AppTheme.Space.s5
        #endif
    }

    public init(text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .font(font)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(.horizontal, textHorizontalPadding)
            .padding(.vertical, textVerticalPadding)
            .background(Color.black.opacity(0.78))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.xSmall))
            .shadow(color: .black.opacity(0.4), radius: 2, x: 0, y: 1)
            .padding(.horizontal, screenHorizontalPadding)
            .accessibilityIdentifier("player.captionCue")
    }
}
