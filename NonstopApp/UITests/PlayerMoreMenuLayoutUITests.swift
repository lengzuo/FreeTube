import XCTest

/// Merged from `PlayerMoreMenuLayoutUITests` + `PlayerPickerOverlayLayoutUITests`.
/// All tests share **one** app launch via class-level setUp/tearDown,
/// avoiding 5 redundant app starts. See docs/ui-tests-together-plan.md — Group 1.
final class PlayerMenuAndPickerLayoutUITests: XCTestCase {

    // MARK: - Class-level shared state

    private static var sharedApp: XCUIApplication!
    private static var skipAllTests = false
    private static let skipReason = "Player did not open within 20 s — network unavailable or video inaccessible"
    private static var skipScreenshot: XCUIScreenshot?

    override class func setUp() {
        super.setUp()
        let a = XCUIApplication()
        a.launchArguments = [
            "--uitesting",
            "--uitesting-disable-tos-player-on-ios",
            "--uitesting-deeplink-video=dQw4w9WgXcQ",
            "--uitesting-open-more-menu",
        ]
        #if os(iOS)
        XCUIDevice.shared.orientation = .portrait
        #endif
        a.launch()
        sharedApp = a
        // Wait for the more menu to appear — the --uitesting-open-more-menu flag
        // opens it on top of the player, so player.view is inaccessible under the sheet.
        skipAllTests = !a.otherElements["player.moreMenu.panel"].firstMatch.waitForExistence(timeout: 20)
        if skipAllTests {
            skipScreenshot = a.screenshot()
        }
    }

    override class func tearDown() {
        #if os(iOS)
        XCUIDevice.shared.orientation = .portrait
        #endif
        sharedApp?.terminate()
        sharedApp = nil
        skipAllTests = false
        skipScreenshot = nil
        super.tearDown()
    }

    // MARK: - Per-test lifecycle

    private var app: XCUIApplication { Self.sharedApp }

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        if let shot = Self.skipScreenshot {
            let attachment = XCTAttachment(screenshot: shot)
            attachment.name = "App state when player failed to load"
            attachment.lifetime = .keepAlways
            add(attachment)
        }
        guard !Self.skipAllTests else { return }
        #if os(iOS)
        XCUIDevice.shared.orientation = .portrait
        #endif
        // Wait for the portrait frame to settle before opening the menu.
        let a2 = app
        let portraitSettled = NSPredicate { _, _ in a2.frame.size.width < a2.frame.size.height }
        _ = XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: portraitSettled, object: nil)], timeout: 5)
        ensureMoreMenuVisible()
    }

    override func tearDown() {
        // If a landscape test just ran, close the menu before returning to portrait.
        // This gives the next setUp a clean state to reopen the menu in portrait.
        let wasLandscape = app.frame.size.width > app.frame.size.height
        #if os(iOS)
        XCUIDevice.shared.orientation = .portrait
        #endif
        if wasLandscape {
            // Wait for the frame to confirm portrait before closing the menu.
            let a = app
            let portraitPred = NSPredicate { _, _ in a.frame.size.width < a.frame.size.height }
            _ = XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: portraitPred, object: nil)], timeout: 5)
            closeMoreMenuIfOpen()
        }
        super.tearDown()
    }

    // MARK: - Helpers

    /// Ensures the more menu is visible; re-opens it if a previous test dismissed it.
    /// Uses two tap attempts in case controls auto-hid before the first tap registered.
    private func ensureMoreMenuVisible() {
        let scrollView = app.otherElements["player.moreMenu.panel"].firstMatch
        if scrollView.waitForExistence(timeout: 5) { return }
        let moreButton = app.buttons["player.moreButton"].firstMatch
        for _ in 0..<3 {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            if moreButton.waitForExistence(timeout: 4) {
                moreButton.tap()
                break
            }
        }
        _ = scrollView.waitForExistence(timeout: 8)
    }

    /// Dismisses the more menu with its close button to restore a clean player state.
    private func closeMoreMenuIfOpen() {
        let cancel = app.buttons["player.panelCloseButton"].firstMatch
        if cancel.waitForExistence(timeout: 5), cancel.isHittable { cancel.tap() }
    }

    /// Rotates to landscape and waits for the frame to confirm the change.
    private func rotateToLandscapeAndWait() {
        #if os(iOS)
        XCUIDevice.shared.orientation = .landscapeLeft
        #endif
        let a = app
        let pred = NSPredicate { _, _ in a.frame.size.width > a.frame.size.height }
        _ = XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: pred, object: nil)], timeout: 5)
    }

    // MARK: - More menu layout tests

    private var morePanel: XCUIElement { app.otherElements["player.moreMenu.panel"].firstMatch }
    private var videoSurface: XCUIElement {
        app.descendants(matching: .any).matching(identifier: "player.videoSurface").firstMatch
    }
    private var closeButton: XCUIElement { app.buttons["player.panelCloseButton"].firstMatch }
    private var lastRow: XCUIElement { app.buttons["player.moreMenu.statsForNerds"].firstMatch }

    private func assertLastRowIsReachableByScrolling() {
        XCTAssertTrue(lastRow.waitForExistence(timeout: 5))
        for _ in 0..<6 where !lastRow.isHittable { morePanel.swipeUp() }
        XCTAssertTrue(lastRow.isHittable, "The last row must be reachable by scrolling")
        XCTAssertTrue(closeButton.isHittable, "The close button must stay visible while the rows scroll")
    }

    func testPortraitMorePanelIsFullWidthAndBelowTheVideo() throws {
        try XCTSkipIf(Self.skipAllTests, Self.skipReason)
        XCTAssertTrue(morePanel.waitForExistence(timeout: 10))
        XCTAssertTrue(videoSurface.exists)

        XCTAssertEqual(morePanel.frame.width, app.frame.width, accuracy: 1)
        XCTAssertGreaterThanOrEqual(morePanel.frame.minY, videoSurface.frame.maxY - 1)
        assertLastRowIsReachableByScrolling()
    }

    func testLandscapeMorePanelIsBesideTheVideo() throws {
        try XCTSkipIf(Self.skipAllTests, Self.skipReason)
        rotateToLandscapeAndWait()
        ensureMoreMenuVisible()
        XCTAssertTrue(morePanel.waitForExistence(timeout: 10))
        XCTAssertTrue(videoSurface.exists)

        XCTAssertGreaterThanOrEqual(morePanel.frame.minX, videoSurface.frame.maxX - 1)
        assertLastRowIsReachableByScrolling()
    }
}
