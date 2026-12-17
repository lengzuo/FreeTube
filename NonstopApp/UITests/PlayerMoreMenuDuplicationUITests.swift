import XCTest

/// The Quality row is always in the more menu, because the video shows no quality button.
final class PlayerMoreMenuDuplicationUITests: XCTestCase {

    // MARK: - Helpers

    private func launchApp(showControls: Bool) -> XCUIApplication {
        let app = XCUIApplication()
        var args: [String] = [
            "--uitesting",
            "--uitesting-disable-tos-player-on-ios",
            "--uitesting-deeplink-video=dQw4w9WgXcQ",
            "--uitesting-open-more-menu",
        ]
        if showControls { args.append("--uitesting-show-controls") }
        app.launchArguments = args
        #if os(iOS)
        XCUIDevice.shared.orientation = .portrait
        #endif
        app.launch()
        return app
    }

    // MARK: - Tests

    func testQualityRowIsInMoreMenuWhenControlsHidden() throws {
        try assertQualityRowIsInMoreMenu(showControls: false)
    }

    func testQualityRowIsInMoreMenuWhenControlsVisible() throws {
        try assertQualityRowIsInMoreMenu(showControls: true)
    }

    private func assertQualityRowIsInMoreMenu(showControls: Bool) throws {
        let app = launchApp(showControls: showControls)
        defer { app.terminate() }

        let menu = app.otherElements["player.moreMenu.panel"].firstMatch
        guard menu.waitForExistence(timeout: 20) else {
            try captureAndSkip("More menu did not appear — network unavailable or video inaccessible", in: app)
        }

        // Give the menu a moment to fully render all rows.
        _ = app.buttons["player.panelCloseButton"].firstMatch.waitForExistence(timeout: 5)

        XCTAssertTrue(
            app.buttons["player.moreMenu.qualityRow"].firstMatch.waitForExistence(timeout: 20),
            "The Quality row must be in the more menu"
        )
    }
}
