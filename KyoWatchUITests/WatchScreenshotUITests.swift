import XCTest

/// Captures the Watch's screens for `scripts/screenshot --device watch` (see docs/development.md).
/// It reads its plan from the runner's environment and skips when there is none. Each shot gets a
/// fresh launch with an isolated store seeded with the plan's fixture. The Watch has no theme
/// picker of its own, so the theme id goes in as a launch argument over a throwaway theme suite
/// (`KYO_WATCH_THEME_SUITE`), and the Watch always shows a theme's dark palette, so every shot is
/// named `dark`.
@MainActor
final class WatchScreenshotUITests: XCTestCase {
    /// The screens this class knows, in the order `--screen all` captures them.
    static let screens = ["watch-today", "watch-recorder", "watch-recorder-paused"]

    override func setUp() {
        super.setUp()
        continueAfterFailure = true
    }

    func testCaptureScreens() throws {
        let plan = try ScreenshotPlan.required()
        for screen in plan.screens where !Self.screens.contains(screen) {
            XCTFail("unknown screen \(screen); known: \(Self.screens.joined(separator: ", "))")
        }
        for theme in plan.themes {
            for textSize in plan.textSizes {
                guard let category = ScreenshotPlan.contentSizeCategories[textSize] else {
                    XCTFail("unknown text size \(textSize)")
                    continue
                }
                for screen in plan.screens where Self.screens.contains(screen) {
                    let name = ScreenshotPlan.name(screen: screen, theme: theme, palette: "dark", textSize: textSize)
                    XCTContext.runActivity(named: name) { _ in
                        capture(screen, named: name, theme: theme, contentSize: category, fixture: plan.fixture)
                    }
                }
            }
        }
    }

    private func capture(_ screen: String, named name: String, theme: String, contentSize: String, fixture: String) {
        let app = XCUIApplication()
        // The argument domain sits above every defaults suite, so the Watch reads this theme id from
        // its fresh theme suite as if the phone had sent it.
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", contentSize, "-kyo.watchTheme.v1", theme]
        app.launchEnvironment["KYO_IN_MEMORY_STORE"] = "1"
        app.launchEnvironment["KYO_WATCH_THEME_SUITE"] = "kyo.watch-theme.screenshots.\(UUID().uuidString)"
        app.launchEnvironment["KYO_SEED_FIXTURE"] = fixture
        app.launchEnvironment["KYO_FAKE_RECORDER"] = screen == "watch-recorder-paused" ? "interrupted" : "recording"
        app.launch()
        defer { app.terminate() }
        guard app.buttons["section-header-tasks"].waitForExistence(timeout: 20) else {
            fail("\(name): Today never appeared", in: app)
            return
        }
        if screen != "watch-today" {
            let record = app.buttons["memo-record"]
            // Record sits below Tasks and Habits; the crown scrolls the list a row or two at a time.
            for _ in 0..<30 where !(record.exists && record.isHittable) {
                XCUIDevice.shared.rotateDigitalCrown(delta: 0.5)
            }
            guard record.exists && record.isHittable else {
                fail("\(name): no Record button", in: app)
                return
            }
            record.tap()
            let anchor = app.buttons[screen == "watch-recorder" ? "recorder-stop" : "recorder-resume"]
            guard anchor.waitForExistence(timeout: 10) else {
                fail("\(name): the recorder never reached its state", in: app)
                return
            }
        }
        Thread.sleep(forTimeInterval: screen == "watch-today" ? 1.2 : 2.5)
        ScreenshotPlan.attachScreen(named: name, to: self)
    }

    private func fail(_ message: String, in app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "failed: \(message)"
        attachment.lifetime = .keepAlways
        add(attachment)
        XCTFail(message)
    }
}