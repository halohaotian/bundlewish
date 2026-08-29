import XCTest

final class BundleWishDeepLinkUITests: XCTestCase {
    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testColdLaunchShowsFirstTab() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.tabBars.buttons["Wishlist"].waitForExistence(timeout: 20))
    }

    func testTabBarButtonsExist() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.tabBars.firstMatch.waitForExistence(timeout: 20))
    }

    func testAppStaysRunning() {
        let app = XCUIApplication()
        app.launch()
        _ = app.wait(for: .runningForeground, timeout: 15)
        sleep(3)
        XCTAssertEqual(app.state, .runningForeground)
    }

    func testDeepLinkToDecision() {
        let app = XCUIApplication()
        app.launchArguments = ["-bundlewish-route", "decision"]
        app.launch()
        let tab = app.tabBars.buttons["Decision"]
        XCTAssertTrue(tab.waitForExistence(timeout: 20))
        XCTAssertTrue(tab.isSelected)
    }

    func testDeepLinkToGifts() {
        let app = XCUIApplication()
        app.launchArguments = ["-bundlewish-route", "gifts"]
        app.launch()
        let tab = app.tabBars.buttons["Gifts"]
        XCTAssertTrue(tab.waitForExistence(timeout: 20))
        XCTAssertTrue(tab.isSelected)
    }

    func testDeepLinkToSettings() {
        let app = XCUIApplication()
        app.launchArguments = ["-bundlewish-route", "settings"]
        app.launch()
        let tab = app.tabBars.buttons["Settings"]
        XCTAssertTrue(tab.waitForExistence(timeout: 20))
        XCTAssertTrue(tab.isSelected)
    }
}
