import XCTest

@MainActor
final class ThemeUITests: XCTestCase {
    /// Names the defaults suite this test's launches keep the theme in, so the relaunch reads what the
    /// first launch wrote and no other test does.
    private let suite = "kyo.theme.ui-tests.\(UUID().uuidString)"

    override func tearDown() {
        UserDefaults().removePersistentDomain(forName: suite)
        super.tearDown()
    }

    func testThePickedThemeIsStillSelectedAfterARelaunch() {
        let app = launchApp()
        openSettings(in: app)
        XCTAssertTrue(waitForSelected(app.buttons["theme-card-bedrock"]), "a fresh launch starts on the Bedrock theme")
        XCTAssertFalse(app.buttons["theme-card-neko"].isSelected)

        app.buttons["theme-card-neko"].tap()

        XCTAssertTrue(waitForSelected(app.buttons["theme-card-neko"]), "a tap applies the theme at once")
        XCTAssertFalse(app.buttons["theme-card-bedrock"].isSelected)
        relaunch(app)
        openSettings(in: app)

        XCTAssertTrue(waitForSelected(app.buttons["theme-card-neko"]))
        XCTAssertFalse(app.buttons["theme-card-bedrock"].isSelected)
    }

    func testEachCardReadsAsOneButtonWithTheThemeName() {
        let app = launchApp()
        openSettings(in: app)

        XCTAssertEqual(app.buttons["theme-card-bedrock"].label, "Bedrock")
        XCTAssertEqual(app.buttons["theme-card-kyo"].label, "Kyo")
        XCTAssertEqual(app.buttons["theme-card-neko"].label, "Neko")
        XCTAssertEqual(app.buttons["theme-card-techo"].label, "Techo")
    }

    /// Katagami Sans (Bedrock), Geist Mono (Neko) and Caveat (Techo) are bundled faces set through `Font.custom(relativeTo:)`,
    /// so a header in either grows with the device text size as the system font does. It measures the
    /// month with the widest name, the one most likely to be squeezed, so the result doesn't depend on
    /// today's date.
    func testHeadersInEveryBundledFaceGrowWithTheDeviceTextSize() {
        for themeID in ["bedrock", "neko", "techo"] {
            let app = launchApp()
            openSettings(in: app)
            app.buttons["theme-card-\(themeID)"].tap()
            XCTAssertTrue(waitForSelected(app.buttons["theme-card-\(themeID)"]))
            app.buttons["settings-done"].tap()
            let widest = showWidestMonthName(in: app)
            let normal = app.staticTexts["month-header"].frame.height

            relaunch(app, textSize: "UICTContentSizeCategoryXXXL")
            showMonth(widest, in: app)
            let large = app.staticTexts["month-header"].frame.height

            XCTAssertGreaterThan(large, normal, "a \(themeID) header scales with the text size")
            app.terminate()
        }
    }

    // MARK: Helpers

    /// Opens the Month, which starts on the current month, and returns how many months ahead of it
    /// the month is whose header is widest, which it then shows.
    private func showWidestMonthName(in app: XCUIApplication) -> Int {
        app.mainViewTab(.month).tap()
        let header = app.staticTexts["month-header"]
        XCTAssertTrue(header.waitForExistence(timeout: 10))
        var widest = (monthsAhead: 0, width: header.frame.width)
        for monthsAhead in 1..<12 {
            page(app, "month-next")
            if header.frame.width > widest.width { widest = (monthsAhead, header.frame.width) }
        }
        for _ in widest.monthsAhead..<11 { page(app, "month-previous") }
        return widest.monthsAhead
    }

    /// Opens the Month and pages `monthsAhead` months from the current one.
    private func showMonth(_ monthsAhead: Int, in app: XCUIApplication) {
        app.mainViewTab(.month).tap()
        XCTAssertTrue(app.staticTexts["month-header"].waitForExistence(timeout: 10))
        for _ in 0..<monthsAhead { page(app, "month-next") }
    }

    private func page(_ app: XCUIApplication, _ control: String) {
        let header = app.staticTexts["month-header"]
        let shown = header.label
        app.buttons[control].tap()
        let changed = NSPredicate(format: "label != %@", shown)
        XCTAssertEqual(XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: changed, object: header)], timeout: 10), .completed)
    }

    private func launchApp(textSize: String? = nil) -> XCUIApplication {
        let app = XCUIApplication()
        if let textSize { app.launchArguments += ["-UIPreferredContentSizeCategoryName", textSize] }
        app.launchEnvironment["KYO_IN_MEMORY_STORE"] = "1"
        app.launchEnvironment["KYO_THEME_SUITE"] = suite
        app.launch()
        return app
    }

    private func openSettings(in app: XCUIApplication) {
        let settings = app.buttons["settings-button"]
        XCTAssertTrue(settings.waitForExistence(timeout: 10))
        settings.tap()
        XCTAssertTrue(app.buttons["theme-card-kyo"].waitForExistence(timeout: 10))
    }

    private func waitForSelected(_ element: XCUIElement, timeout: TimeInterval = 10) -> Bool {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isSelected == true"), object: element)
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }

    /// Terminates the app, waits for the process to be gone, then launches it again with the same launch environment.
    private func relaunch(_ app: XCUIApplication, textSize: String? = nil) {
        app.terminate()
        XCTAssertTrue(app.wait(for: .notRunning, timeout: 10), "the app is still running after terminate")
        if let textSize { app.launchArguments += ["-UIPreferredContentSizeCategoryName", textSize] }
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10), "the app isn't in the foreground after launch")
    }
}
