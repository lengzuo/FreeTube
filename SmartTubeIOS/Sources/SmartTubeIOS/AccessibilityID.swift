import Foundation

enum AccessibilityID {
    enum WatchPage {
        static let list = "watchPage.list"
        static let noRelatedLabel = "watchPage.noRelatedLabel"
        static let loadMoreIndicator = "watchPage.loadMoreIndicator"
        static let titleButton = "watchPage.titleButton"
        static let channelButton = "watchPage.channelButton"
        static let likeButton = "watchPage.likeButton"
        static let dislikeButton = "watchPage.dislikeButton"
        static let shareButton = "watchPage.shareButton"
        static let saveButton = "watchPage.saveButton"
        static let descriptionDoneButton = "watchPage.descriptionDoneButton"
        static let progressBar = "watchPage.progressBar"

        static func row(videoId: String) -> String { "watchPage.row.\(videoId)" }
    }

    struct PlayerStrip {
        let back: String
        let previous: String
        let seekBack: String
        let seekForward: String
        let next: String
        let speed: String
        let more: String

        static let tos = PlayerStrip(
            back: "tosPlayer.backButton", previous: "tosPlayer.previousButton",
            seekBack: "tosPlayer.seekBackButton", seekForward: "tosPlayer.seekForwardButton",
            next: "tosPlayer.nextButton", speed: "tosPlayer.speedButton", more: "tosPlayer.moreButton")

        static let standard = PlayerStrip(
            back: "player.backButton", previous: "player.prevBtn",
            seekBack: "player.seekBackButton", seekForward: "player.seekForwardButton",
            next: "player.nextBtn", speed: "player.strip.speedButton", more: "player.moreButton")
    }

    enum Player {
        static let titleLabel = "player.titleLabel"
        static let channelName = "player.channelName"
        static let pipButton = "player.pipButton"
        static let airPlayButton = "player.airPlayButton"
        static let videoSurface = "player.videoSurface"
        static let moreMenuScrollView = "player.moreMenu.scrollView"
        static let speedPicker = "player.speedPicker"
        static let qualityPicker = "player.qualityPicker"
        static let sleepTimerPicker = "player.sleepTimerPicker"
        static let captionPicker = "player.captionPicker"
        static let audioTrackPicker = "player.audioTrackPicker"
        static let captionPickerOff = "player.captionPicker.off"
        static let audioTrackPickerAuto = "player.audioTrackPicker.auto"
        static let descriptionSheet = "player.descriptionSheet"
        static let commentsSheet = "player.commentsSheet"
        static let moreMenuShareRow = "player.moreMenu.shareRow"

        static func captionPickerTrack(id: some CustomStringConvertible) -> String {
            "player.captionPicker.track.\(id)"
        }
        static func audioTrackPickerTrack(id: some CustomStringConvertible) -> String {
            "player.audioTrackPicker.track.\(id)"
        }
    }

    enum TOSPlayer {
        static let landscapeLockButton = "tosPlayer.landscapeLockButton"
        static let undoAutoSkipToast = "tosPlayer.undoAutoSkipToast"
        static let reportSegmentButton = "tosPlayer.reportSegmentButton"
        static let videoSurface = "tosPlayer.videoSurface"
        static let skipToast = "tosPlayer.skipToast"
        static let brightnessHUD = "tosPlayer.brightnessHUD"
        static let volumeHUD = "tosPlayer.volumeHUD"
        static let commentsOverlay = "tosPlayer.commentsOverlay"
        static let chaptersOverlay = "tosPlayer.chaptersOverlay"

        static func chapterRow(id: UUID) -> String { "tosPlayer.chaptersOverlay.chapter.\(id)" }
    }

    enum TOSMoreMenu {
        static let landscapeLockRow = "tosPlayer.moreMenu.landscapeLockRow"
        static let chaptersRow = "tosPlayer.moreMenu.chaptersRow"
        static let loopRow = "tosPlayer.moreMenu.loopRow"
        static let sleepTimerRow = "tosPlayer.moreMenu.sleepTimerRow"
        static let audioOnlyRow = "tosPlayer.moreMenu.audioOnlyRow"
    }

    enum Transcript {
        static let button = "player.transcriptButton"
        static let moreMenuRow = "player.moreMenu.transcriptRow"
        static let panel = "player.transcript.panel"
        static let closeButton = "player.transcript.closeButton"
        static let followButton = "player.transcript.followButton"

        static func row(_ index: Int) -> String { "player.transcript.row.\(index)" }
    }

    enum Settings {
        static let audioOnlyToggle = "settings.audioOnlyToggle"
    }
}
