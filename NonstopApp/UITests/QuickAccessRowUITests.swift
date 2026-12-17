import XCTest

/// The actions of the former quick-access row are in the more menu on iPhone and iPad.
final class QuickAccessRowUITests: XCTestCase {

    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "--uitesting",
            "--uitesting-disable-tos-player-on-ios",
            "--uitesting-show-controls",
            "--uitesting-disable-sponsorblock",
        ]
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Helpers

    /// Opens a video from the home feed and waits for the player to appear.
    /// Skips the test if the network is unavailable.
    private func openPlayerFromHome() throws {
        UITestHelpers.tapTab(named: "Home", in: app)
        guard let card = UITestHelpers.waitForVideoCards(in: app, timeout: 20) else {
            try captureAndSkip("No video cards on Home — network unavailable or feed empty", in: app)
        }
        guard UITestHelpers.openPlayer(from: card, in: app) else {
            try captureAndSkip("Player did not open within 15 s — network unavailable or timing-dependent", in: app)
        }
        _ = app.staticTexts["player.titleLabel"].firstMatch.waitForExistence(timeout: 5)
    }

    private func openMoreMenu() {
        let moreButton = app.buttons["player.moreButton"].firstMatch
        XCTAssertTrue(moreButton.waitForExistence(timeout: 10))
        moreButton.tap()
        XCTAssertTrue(app.otherElements["player.moreMenu.panel"].firstMatch.waitForExistence(timeout: 5))
    }

    private func openPicker(row identifier: String, picker: String) {
        let row = app.buttons[identifier].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 20), "\(identifier) is not in the more menu")
        row.tap()
        XCTAssertTrue(
            app.descendants(matching: .any)[picker].firstMatch.waitForExistence(timeout: 5),
            "\(identifier) must open \(picker)")
    }

    func testVideoShowsNoQuickAccessRow() throws {
        try openPlayerFromHome()
        XCTAssertTrue(app.buttons["player.playPauseButton"].firstMatch.waitForExistence(timeout: 10))
        XCTAssertFalse(app.otherElements["player.quickAccessRow"].exists)
        XCTAssertFalse(app.buttons["player.audioOnlyButton"].exists)
    }

    func testSpeedRowOpensPicker() throws {
        try openPlayerFromHome()
        openMoreMenu()
        openPicker(row: "player.moreMenu.speedRow", picker: "player.speedPicker")
    }

    func testQualityRowOpensPicker() throws {
        try openPlayerFromHome()
        openMoreMenu()
        openPicker(row: "player.moreMenu.qualityRow", picker: "player.qualityPicker")
    }

    func testSleepTimerRowOpensPicker() throws {
        try openPlayerFromHome()
        openMoreMenu()
        openPicker(row: "player.moreMenu.sleepTimerRow", picker: "player.sleepTimerPicker")
    }
}
