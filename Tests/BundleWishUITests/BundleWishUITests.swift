// BundleWishUITests — XCUITest E2E tests for the app's main flows.
// Per memory rule: XCUITest is the reliable way to verify SwiftUI sheet triggers
// in unattended cron (cliclick + osascript clicks are unreliable on simulator).

import XCTest

final class BundleWishUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    func test_01_app_launches_and_shows_wishlist() throws {
        XCTAssertTrue(app.staticTexts["Wishlist"].waitForExistence(timeout: 5))
    }

    func test_02_all_tabs_accessible() throws {
        // Tab bar should have: Wishlist / Decision / Gifts / Settings
        let wishlist = app.tabBars.buttons["Wishlist"]
        let decision = app.tabBars.buttons["Decision"]
        let gifts = app.tabBars.buttons["Gifts"]
        let settings = app.tabBars.buttons["Settings"]

        XCTAssertTrue(wishlist.waitForExistence(timeout: 5))
        XCTAssertTrue(decision.exists)
        XCTAssertTrue(gifts.exists)
        XCTAssertTrue(settings.exists)
    }

    func test_03_tap_decision_tab() throws {
        app.tabBars.buttons["Decision"].tap()
        // The Decision tab should show "Decision" navigation title
        XCTAssertTrue(app.navigationBars["Decision"].waitForExistence(timeout: 3))
    }

    func test_04_tap_gifts_tab() throws {
        app.tabBars.buttons["Gifts"].tap()
        XCTAssertTrue(app.navigationBars["Gifts"].waitForExistence(timeout: 3))
    }

    func test_05_tap_settings_tab() throws {
        app.tabBars.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 3))
    }

    func test_06_settings_has_export_button() throws {
        app.tabBars.buttons["Settings"].tap()
        XCTAssertTrue(app.buttons["Export wishlist as JSON"].waitForExistence(timeout: 3))
    }

    func test_07_decision_card_verdict_text_visible() throws {
        // We seeded samples, so the Decision tab should show a verdict
        app.tabBars.buttons["Decision"].tap()
        // One of: BUY / WAIT / SKIP — sample data has prices below threshold
        let buyText = app.staticTexts["BUY"]
        let waitText = app.staticTexts["WAIT"]
        let skipText = app.staticTexts["SKIP"]
        XCTAssertTrue(buyText.waitForExistence(timeout: 3) ||
                      waitText.exists ||
                      skipText.exists,
                      "Expected a verdict (BUY/WAIT/SKIP) on the Decision tab")
    }

    func test_08_no_crash_on_tab_cycle() throws {
        // Cycle through all tabs to make sure nothing crashes
        let tabs = ["Wishlist", "Decision", "Gifts", "Settings"]
        for tab in tabs {
            app.tabBars.buttons[tab].tap()
            // If a tab crashed, the app would not be running
            XCTAssertTrue(app.exists, "App crashed when tapping \(tab) tab")
        }
    }
}
