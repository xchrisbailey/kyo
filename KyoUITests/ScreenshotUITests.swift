import XCTest

/// Captures named screens for `scripts/screenshot` (see docs/development.md). It reads its plan
/// from the runner's environment and skips when there is none, so the normal suite launches
/// nothing here. Each shot gets a fresh launch: an in-memory store seeded with the plan's fixture,
/// the fake calendar, and the theme and palette preference set once per pair through Settings, the
/// way a person sets them.
@MainActor
final class ScreenshotUITests: XCTestCase {
    /// The screens this class knows, in the order `--screen all` captures them.
    static let screens = [
        "today", "month", "settings", "memos", "memo-detail", "memo-task", "recorder", "recorder-paused", "habit-form",
    ]

    /// The seeded Voice memo, `SeedFixture.voiceMemoID` in the app.
    private let voiceMemoID = "5EED0000-0000-4000-8000-000000000001"

    override func setUp() {
        super.setUp()
        // One screen that can't be reached shouldn't cost the rest of the matrix.
        continueAfterFailure = true
    }

    func testCaptureScreens() throws {
        let plan = try ScreenshotPlan.required()
        for screen in plan.screens where !Self.screens.contains(screen) {
            XCTFail("unknown screen \(screen); known: \(Self.screens.joined(separator: ", "))")
        }
        for textSize in plan.textSizes where ScreenshotPlan.contentSizeCategories[textSize] == nil {
            XCTFail("unknown text size \(textSize)")
        }
        for theme in plan.themes {
            for palette in plan.palettes {
                let suite = "kyo.theme.screenshots.\(theme)-\(palette).\(UUID().uuidString)"
                guard choose(theme: theme, palette: palette, suite: suite) else { continue }
                for textSize in plan.textSizes {
                    guard let category = ScreenshotPlan.contentSizeCategories[textSize] else { continue }
                    for screen in plan.screens where Self.screens.contains(screen) {
                        let name = ScreenshotPlan.name(screen: screen, theme: theme, palette: palette, textSize: textSize)
                        XCTContext.runActivity(named: name) { _ in
                            capture(screen, named: name, suite: suite, contentSize: category, fixture: plan.fixture)
                        }
                    }
                }
            }
        }
    }

    // MARK: Theme and palette

    /// Picks the theme and palette preference in Settings, in a launch of their own, so every later
    /// launch with `suite` starts in them.
    private func choose(theme: String, palette: String, suite: String) -> Bool {
        let app = XCUIApplication()
        app.launchEnvironment["KYO_IN_MEMORY_STORE"] = "1"
        app.launchEnvironment["KYO_THEME_SUITE"] = suite
        app.launch()
        defer { app.terminate() }
        let settings = app.buttons["settings-button"]
        guard settings.waitForExistence(timeout: 15) else { return fail("Settings button never appeared", in: app) }
        settings.tap()
        let card = app.buttons["theme-card-\(theme)"]
        guard card.waitForExistence(timeout: 10) else { return fail("no theme \(theme)", in: app) }
        card.tap()
        guard waitForSelected(card) else { return fail("theme \(theme) wasn't selected", in: app) }
        let picker = app.segmentedControls["palette-picker"]
        let segment = picker.buttons[palette.capitalized] // label-query: the segments of the system control carry no identifiers
        guard segment.waitForExistence(timeout: 10) else { return fail("no palette \(palette)", in: app) }
        segment.tap()
        guard waitForSelected(segment) else { return fail("palette \(palette) wasn't selected", in: app) }
        return true
    }

    // MARK: Screens

    private func capture(_ screen: String, named name: String, suite: String, contentSize: String, fixture: String) {
        let app = XCUIApplication()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", contentSize]
        app.launchEnvironment["KYO_IN_MEMORY_STORE"] = "1"
        app.launchEnvironment["KYO_THEME_SUITE"] = suite
        app.launchEnvironment["KYO_FAKE_CALENDAR"] = "full"
        app.launchEnvironment["KYO_SEED_FIXTURE"] = fixture
        app.launchEnvironment["KYO_FAKE_RECORDER"] = screen == "recorder-paused" ? "interrupted" : "recording"
        app.launch()
        defer { app.terminate() }
        guard app.buttons["settings-button"].waitForExistence(timeout: 15) else {
            _ = fail("\(name): Today never appeared", in: app)
            return
        }

        let reached: Bool
        switch screen {
        case "today":
            reached = app.buttons["section-header-tasks"].waitForExistence(timeout: 10)
        case "month":
            app.mainViewTab(.month).tap()
            reached = app.staticTexts["month-header"].waitForExistence(timeout: 10)
        case "settings":
            app.buttons["settings-button"].tap()
            reached = app.segmentedControls["palette-picker"].waitForExistence(timeout: 10)
        case "memos":
            collapseSectionsAboveMemos(in: app)
            reached = reveal(app.buttons["section-link-memos"], in: app) && tap(app.buttons["section-link-memos"])
                && app.searchFields.firstMatch.waitForExistence(timeout: 10)
        case "memo-detail":
            reached = openVoiceMemo(in: app)
        case "memo-task":
            reached = openVoiceMemo(in: app) && reveal(app.buttons["memo-to-task"], in: app, onToday: false) && tap(app.buttons["memo-to-task"])
                && app.navigationBars["Memo → Task"].waitForExistence(timeout: 10) // label-query: the system navigation bar is named by its title
        case "recorder", "recorder-paused":
            reached = openAddItem("add-item-voice-memo", in: app)
                && app.buttons[screen == "recorder" ? "recorder-stop" : "recorder-resume"].waitForExistence(timeout: 10)
        case "habit-form":
            reached = openAddItem("add-item-habit", in: app)
                && app.textFields["Habit name"].waitForExistence(timeout: 10) // label-query: the form's name field is found by its accessibility label, as the habit tests do
        default:
            reached = false
        }
        guard reached else {
            _ = fail("\(name): couldn't reach the screen", in: app)
            return
        }
        if screen == "memo-task" || screen == "habit-form" { dismissKeyboardTip(in: app) }
        // Let sheets, the keyboard and the recorder's waveform settle before the shot.
        Thread.sleep(forTimeInterval: screen.hasPrefix("recorder") ? 2.5 : 1.2)
        ScreenshotPlan.attachScreen(named: name, to: self)
    }

    /// At the largest text sizes Today's Tasks rows fill the screen and stop swipes from scrolling
    /// past them. The memo screens are sheets over Today, so collapsing the sections above Memos
    /// changes little in the shot and brings the memos within reach.
    private func collapseSectionsAboveMemos(in app: XCUIApplication) {
        for section in ["schedule", "tasks", "habits"] {
            let header = app.buttons["section-header-\(section)"]
            if reveal(header, in: app), header.value as? String == "expanded" { header.tap() }
        }
    }

    private func openVoiceMemo(in app: XCUIApplication) -> Bool {
        collapseSectionsAboveMemos(in: app)
        let row = app.buttons["memo-open-\(voiceMemoID)"]
        return reveal(row, in: app) && tap(row) && app.buttons["memo-audio-play"].waitForExistence(timeout: 10)
    }

    private func openAddItem(_ item: String, in app: XCUIApplication) -> Bool {
        let add = app.buttons["add-item"]
        guard add.waitForExistence(timeout: 10) else { return false }
        add.tap()
        let entry = app.buttons[item]
        return entry.waitForExistence(timeout: 10) && tap(entry)
    }

    /// Swipes up until `element` can be tapped. Today is long at large text sizes, and on Today a row
    /// counts only once it's clear of the floating + button, which would take the tap.
    private func reveal(_ element: XCUIElement, in app: XCUIApplication, onToday: Bool = true, attempts: Int = 30) -> Bool {
        _ = element.waitForExistence(timeout: 5)
        func ready() -> Bool {
            guard element.exists, element.isHittable else { return false }
            return !onToday || element.frame.maxY < app.buttons["add-item"].frame.minY
        }
        for _ in 0..<attempts where !ready() {
            app.swipeUp()
        }
        return ready()
    }

    /// The first keyboard on a fresh simulator brings a slide-to-type tip that covers the screen.
    private func dismissKeyboardTip(in app: XCUIApplication) {
        let tip = app.buttons["Continue"] // label-query: the system keyboard tip has no identifier
        if tip.waitForExistence(timeout: 2) { tip.tap() }
    }

    private func tap(_ element: XCUIElement) -> Bool {
        element.tap()
        return true
    }

    private func waitForSelected(_ element: XCUIElement, timeout: TimeInterval = 10) -> Bool {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isSelected == true"), object: element)
        return XCTWaiter.wait(for: [expectation], timeout: timeout) == .completed
    }

    /// Records the failure with what the screen showed, and lets the run carry on.
    private func fail(_ message: String, in app: XCUIApplication) -> Bool {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "failed: \(message)"
        attachment.lifetime = .keepAlways
        add(attachment)
        XCTFail(message)
        return false
    }
}

