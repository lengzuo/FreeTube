import NonstopIOSCore
import SwiftUI

// MARK: - ShortsPresentation
//
// Shared Identifiable wrapper used by BrowseView and ChannelView to present
// ShortsPlayerView via .fullScreenCover(item:).

struct ShortsPresentation: Identifiable {
    let id = UUID()
    let videos: [Video]
    let startIndex: Int
}

// MARK: - ChannelDestination
//
// Identifiable wrapper used to drive navigationDestination(item:) for channel navigation
// triggered by the .openChannel NotificationCenter event.

struct ChannelDestination: Identifiable, Hashable {
    let channelId: String
    var id: String { channelId }
}

// MARK: - Shared layout constants

/// tvOS: fixed 4 columns (flexible) — predictable across all TV sizes.
#if os(tvOS)
let videoGridColumns = [
    GridItem(.flexible(), spacing: AppTheme.Space.s7),
    GridItem(.flexible(), spacing: AppTheme.Space.s7),
    GridItem(.flexible(), spacing: AppTheme.Space.s7),
    GridItem(.flexible(), spacing: AppTheme.Space.s7),
]
let videoGridRowSpacing: CGFloat = AppTheme.Space.s7
#else
let videoGridRowSpacing: CGFloat = AppTheme.Space.s3

/// Fixed (not adaptive) columns avoid the rotation hit-test mismatch of issue #82.
func videoGridColumns(_ settings: AppSettings, landscape: Bool) -> [GridItem] {
    let count = landscape ? settings.gridColumnsLandscape : settings.gridColumnsPortrait
    return Array(repeating: GridItem(.flexible(), spacing: videoGridRowSpacing), count: count)
}
#endif

// MARK: - Layout orientation

private struct IsLandscapeLayoutKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// `true` when the root window is wider than tall; set by `RootView`.
    var isLandscapeLayout: Bool {
        get { self[IsLandscapeLayoutKey.self] }
        set { self[IsLandscapeLayoutKey.self] = newValue }
    }
}

// MARK: - Player control strip

struct PlayerPanelArea: Equatable {
    var top: CGFloat = 0
    var height: CGFloat = 0
    var bottomInset: CGFloat = 0
}

private struct PlayerPanelAreaKey: EnvironmentKey {
    static let defaultValue = PlayerPanelArea()
}

private struct PlayerControlStripHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    /// Height that the watch page reserves below the video for the player's own control strip; 0 = no strip.
    var playerControlStripHeight: CGFloat {
        get { self[PlayerControlStripHeightKey.self] }
        set { self[PlayerControlStripHeightKey.self] = newValue }
    }

    var playerPanelArea: PlayerPanelArea {
        get { self[PlayerPanelAreaKey.self] }
        set { self[PlayerPanelAreaKey.self] = newValue }
    }
}

// MARK: - Accent color

extension AppSettings.AccentColorChoice {
    /// `nil` falls back to the `AccentColor` asset.
    public var color: Color? {
        switch self {
        case .system: return nil
        case .red: return .red
        case .orange: return .orange
        case .yellow: return .yellow
        case .green: return .green
        case .mint: return .mint
        case .teal: return .teal
        case .blue: return .blue
        case .indigo: return .indigo
        case .purple: return .purple
        case .pink: return .pink
        }
    }

    var displayName: String {
        switch self {
        case .system: return String(localized: "Default", bundle: .module)
        case .red: return String(localized: "Red", bundle: .module)
        case .orange: return String(localized: "Orange", bundle: .module)
        case .yellow: return String(localized: "Yellow", bundle: .module)
        case .green: return String(localized: "Green", bundle: .module)
        case .mint: return String(localized: "Mint", bundle: .module)
        case .teal: return String(localized: "Teal", bundle: .module)
        case .blue: return String(localized: "Blue", bundle: .module)
        case .indigo: return String(localized: "Indigo", bundle: .module)
        case .purple: return String(localized: "Purple", bundle: .module)
        case .pink: return String(localized: "Pink", bundle: .module)
        }
    }
}

// MARK: - DownloadAlertItem

/// Shared alert payload used by views that trigger video downloads.
struct DownloadAlertItem: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

// MARK: - AppSymbol
//
// Single source of truth for SF Symbol names used across the app.
// Use these constants instead of raw strings in Image(systemName:) and Label(..., systemImage:).

enum AppSymbol {
    // MARK: - Navigation tabs
    static let home = "house.fill"
    static let search = "magnifyingglass"
    static let library = "square.stack.fill"
    static let channel = "person.crop.circle.fill"
    static let settings = "gearshape.fill"

    // MARK: - Navigation / chevrons
    static let chevronLeft = "chevron.left"
    static let chevronUp = "chevron.up"
    static let chevronDown = "chevron.down"

    // MARK: - Playback controls
    static let previousTrack = "backward.end.fill"
    static let nextTrack = "forward.end.fill"
    static let previousChapter = "backward.end.alt.fill"
    static let nextChapter = "forward.end.alt.fill"
    static let thumbsUp = "hand.thumbsup"
    static let thumbsDown = "hand.thumbsdown"
    static let thumbsUpFill = "hand.thumbsup.fill"
    static let thumbsDownFill = "hand.thumbsdown.fill"
    static let saveToPlaylist = "text.badge.plus"
    static let playFill = "play.fill"
    static let pauseFill = "pause.fill"
    static let more = "ellipsis"
    static let refresh = "arrow.clockwise"
    static let airPlay = "airplayvideo"
    static let fullScreen = "arrow.up.left.and.arrow.down.right"
    static let speed = "speedometer"
    static let sleepTimer = "moon.zzz"
    static let loop = "repeat"
    static let chapters = "list.bullet.rectangle"
    static let comments = "bubble.left.and.bubble.right"
    static let exitFullScreen = "arrow.down.right.and.arrow.up.left"
    static let skipForward = "forward.fill"
    static let undo = "arrow.uturn.backward"
    static let report = "flag"

    // MARK: - Actions
    static let checkmark = "checkmark"
    static let xmark = "xmark"
    static let xmarkCircle = "xmark.circle.fill"
    static let share = "square.and.arrow.up"
    static let copyDoc = "doc.on.doc"
    static let download = "arrow.down.to.line"
    static let watchLater = "clock.badge"
    static let audioOnly = "waveform.circle"
    static let transcript = "text.alignleft"
    static let fillSearch = "arrow.up.left"
    static let removeCircle = "minus.circle.fill"

    // MARK: - Status / info
    static let warning = "exclamationmark.triangle.fill"
    static let clock = "clock"
    static let questionCircle = "questionmark.circle"
    static let qrcode = "qrcode"

    // MARK: - People / account
    static let personCircle = "person.crop.circle"
    static let personRectangle = "person.crop.rectangle"
    static let personCircleQuestion = "person.crop.circle.badge.questionmark"
    static let personCircleWarning = "person.crop.circle.badge.exclamationmark"

    // MARK: - Content
    static let stackLayers = "square.stack"
    static let tvMediabox = "tv.and.mediabox"
    static let tvPlay = "play.tv"
}

enum PlaybackSpeedText {
    static func compact(_ speed: Double) -> String {
        "\(speed.formatted(.number.precision(.fractionLength(0...2))))\u{d7}"
    }

    static func title(for speed: Double) -> Text {
        speed == 1.0 ? Text("Normal (1\u{d7})", bundle: .module) : Text(verbatim: compact(speed))  // verbatim: number
    }
}
