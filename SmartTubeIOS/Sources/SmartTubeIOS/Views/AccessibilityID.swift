/// Accessibility identifiers shared by views and UI tests (WS3-T3.3).
enum AccessibilityID {
    enum Settings {
        static let audioOnlyToggle = "settings.audioOnlyToggle"
    }

    enum Transcript {
        static let button = "player.transcriptButton"
        static let panel = "player.transcript.panel"
        static let closeButton = "player.transcript.closeButton"
        static let followButton = "player.transcript.followButton"
        static func row(_ index: Int) -> String { "player.transcript.row.\(index)" }
    }

    enum TOSPlayer {
        static let audioOnlyRow = "tosPlayer.moreMenu.audioOnlyRow"
    }
}
