import SmartTubeIOSCore
import SwiftUI

// MARK: - CaptionCueView
//
// Renders the active caption cue over the video.
// Positioned at the bottom of the player just above the progress bar.
// The viewer selects the text size and the background color.

public struct CaptionCueView: View {
    public let text: String
    let textSize: AppSettings.CaptionTextSize
    let background: AppSettings.CaptionBackground

    @ScaledMetric(relativeTo: .title3) private var standardPointSize: CGFloat = 20

    private var font: Font {
        #if os(tvOS)
        .headline
        #else
        .system(size: standardPointSize * textSize.scale, weight: .semibold)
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

    public init(
        text: String, textSize: AppSettings.CaptionTextSize = .standard,
        background: AppSettings.CaptionBackground = .dark
    ) {
        self.text = text
        self.textSize = textSize
        self.background = background
    }

    public var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(background.textColor)
            .shadow(color: .black.opacity(background == .none ? 0.9 : 0), radius: 2, x: 0, y: 1)
            .multilineTextAlignment(.center)
            .padding(.horizontal, textHorizontalPadding)
            .padding(.vertical, textVerticalPadding)
            .background {
                RoundedRectangle(cornerRadius: AppTheme.Radius.xSmall)
                    .fill(background.color)
                    .shadow(color: .black.opacity(background == .none ? 0 : 0.4), radius: 2, x: 0, y: 1)
            }
            .padding(.horizontal, screenHorizontalPadding)
            .accessibilityIdentifier(AccessibilityID.Player.captionCue)
    }
}

extension AppSettings.CaptionBackground {
    var color: Color {
        switch self {
        case .none: .clear
        case .dark: .black.opacity(0.78)
        case .black: .black
        case .white: .white
        case .yellow: Color(red: 1, green: 0.87, blue: 0.2)
        case .blue: Color(red: 0.11, green: 0.25, blue: 0.7)
        }
    }

    var textColor: Color {
        switch self {
        case .none, .dark, .black, .blue: .white
        case .white, .yellow: .black
        }
    }

    var displayName: Text {
        switch self {
        case .none: Text("None", bundle: .module)
        case .dark: Text("Dark", bundle: .module)
        case .black: Text("Black", bundle: .module)
        case .white: Text("White", bundle: .module)
        case .yellow: Text("Yellow", bundle: .module)
        case .blue: Text("Blue", bundle: .module)
        }
    }
}

extension AppSettings.CaptionTextSize {
    @MainActor static var deviceDefault: Self {
        #if os(iOS)
        UIDevice.current.userInterfaceIdiom == .phone ? .extraSmall : .standard
        #else
        .standard
        #endif
    }
}
