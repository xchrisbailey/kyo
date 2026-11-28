import XCTest

/// The bottom bar's switch between Today and Month, and what keeps running underneath while Month is showing.
@MainActor
final class MonthUITests: XCTestCase {
    /// Today's cell identifier, as the grid names it, for the device's current day.
    private func dayIdentifier(offsetFromToday offset: Int = 0) -> String {
        let day = Calendar.current.date(byAdding: .day, value: offset, to: .now) ?? .now
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: day)
        return String(format: "month-day-%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    /// A cell identifier for a day of the month `monthOffset` months from the current one.
    private func dayIdentifier(inMonthOffset monthOffset: Int, day: Int) -> String {
        let calendar = Calendar.current
        var parts = calendar.dateComponents([.year, .month], from: calendar.date(byAdding: .month, value: monthOffset, to: .now) ?? .now)
        parts.day = day
        return String(format: "month-day-%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    func testSwitchingToMonthAndBackKeepsTodaysTypedTaskAndOpensMonthOnTodayEachTime() throws {
        let app = launchApp()
        let today = app.mainViewTab(.today)
        let month = app.mainViewTab(.month)
        XCTAssertTrue(today.waitForExistence(timeout: 10))
        XCTAssertEqual(month.label, "Month")
        XCTAssertTrue(today.isSelected)
        XCTAssertFalse(month.isSelected)

        // A task typed on Today and not submitted.
        app.buttons["add-item"].tap()
        app.buttons["add-item-task"].tap()
        let field = app.textFields["new-task"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText("Buy milk")

        // The tab bar stays under the keyboard, so put the keyboard away by dragging Today down.
        let todayScroll = app.scrollViews.containing(.textField, identifier: "new-task").firstMatch
        todayScroll.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
            .press(forDuration: 0.05, thenDragTo: todayScroll.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)))
        XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: 10))
        month.tap()

        XCTAssertTrue(app.staticTexts["month-header"].waitForExistence(timeout: 10))
        XCTAssertTrue(month.isSelected)
        XCTAssertFalse(today.isSelected)
        XCTAssertTrue(today.exists && month.exists, "the bar stays on Month")
        XCTAssertTrue(app.staticTexts["month-summary-empty"].exists)
        XCTAssertEqual(app.staticTexts["month-summary-empty"].label, "Nothing on this day")
        XCTAssertTrue(app.descendants(matching: .any)["month-legend"].exists)
        XCTAssertFalse(app.textFields["new-task"].exists)
        let todayCell = app.buttons[dayIdentifier()]
        XCTAssertTrue(todayCell.exists)
        XCTAssertTrue(todayCell.label.contains("Today"), todayCell.label)
        XCTAssertTrue(todayCell.isSelected)

        // Another day takes the selection and the Day summary's heading.
        let titleOnToday = app.staticTexts["month-summary-title"].label
        let other = app.buttons[dayIdentifier(offsetFromToday: Calendar.current.component(.day, from: .now) == 1 ? 1 : -1)]
        other.tap()
        XCTAssertTrue(other.isSelected)
        XCTAssertFalse(todayCell.isSelected)
        XCTAssertNotEqual(app.staticTexts["month-summary-title"].label, titleOnToday)

        // Back on Today, the draft is as it was left.
        today.tap()
        let draft = app.textFields["new-task"]
        XCTAssertTrue(draft.waitForExistence(timeout: 10))
        XCTAssertEqual(draft.value as? String, "Buy milk")

        // Month opens on Today again every time.
        month.tap()
        XCTAssertTrue(todayCell.waitForExistence(timeout: 10))
        XCTAssertTrue(todayCell.isSelected)

        // + → Task from Month goes to Today and focuses the task field, draft intact.
        app.buttons["add-item"].tap()
        app.buttons["add-item-task"].tap()
        let returned = app.textFields["new-task"]
        XCTAssertTrue(returned.waitForExistence(timeout: 10))
        XCTAssertTrue(today.isSelected)
        XCTAssertEqual(returned.value as? String, "Buy milk")
        let hasFocus = NSPredicate(format: "hasKeyboardFocus == true")
        XCTAssertEqual(XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: hasFocus, object: returned)], timeout: 10), .completed)
    }

    func testMemoSheetsOpenOverMonthAndLeaveYouThere() throws {
        let app = launchApp()
        let month = app.mainViewTab(.month)
        XCTAssertTrue(month.waitForExistence(timeout: 10))
        month.tap()
        XCTAssertTrue(app.staticTexts["month-header"].waitForExistence(timeout: 10))

        app.buttons["add-item"].tap()
        app.buttons["add-item-written-memo"].tap()
        XCTAssertTrue(app.textFields["memo-compose-text"].waitForExistence(timeout: 10))

        app.buttons["memo-compose-cancel"].tap()

        XCTAssertTrue(app.staticTexts["month-header"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.mainViewTab(.month).isSelected)
    }

    func testMonthAndTodayEachOpenAtTheTopWhateverTheOtherWasScrolledTo() throws {
        // At an accessibility text size Month is taller than the screen too, so it can't hide behind a clamped offset.
        let app = launchApp(textSize: "UICTContentSizeCategoryAccessibilityXXXL")
        let month = app.mainViewTab(.month)
        XCTAssertTrue(month.waitForExistence(timeout: 10))
        for index in 1...3 { addTask("Task \(index)", to: app) }
        app.swipeUp()
        app.swipeUp()
        XCTAssertFalse(app.descendants(matching: .any)["task-count-summary"].isHittable, "Today is scrolled away from its top")

        month.tap()

        XCTAssertTrue(app.staticTexts["month-header"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["month-header"].isHittable)
        XCTAssertTrue(app.buttons[dayIdentifier()].isHittable)

        app.mainViewTab(.today).tap()

        let summary = app.descendants(matching: .any)["task-count-summary"]
        XCTAssertTrue(summary.waitForExistence(timeout: 10))
        XCTAssertTrue(summary.isHittable)

        // + → Task from Month scrolls Today to the new field, past the tasks above it.
        month.tap()
        XCTAssertTrue(app.staticTexts["month-header"].waitForExistence(timeout: 10))
        app.buttons["add-item"].tap()
        app.buttons["add-item-task"].tap()
        let field = app.textFields["new-task"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        let isShown = NSPredicate(format: "isHittable == true")
        XCTAssertEqual(XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: isShown, object: field)], timeout: 10), .completed)
    }

    func testChevronsAndSwipesMoveBetweenMonthsAndJumpBackReturnsToTodayWithTheCurrentMonth() throws {
        let app = launchApp()
        let month = app.mainViewTab(.month)
        XCTAssertTrue(month.waitForExistence(timeout: 10))
        month.tap()
        let header = app.staticTexts["month-header"]
        XCTAssertTrue(header.waitForExistence(timeout: 10))
        let currentHeader = header.label
        let previous = app.buttons["month-previous"]
        let next = app.buttons["month-next"]
        let jumpBack = app.buttons["month-jump-back"]
        XCTAssertEqual(previous.label, "Previous month")
        XCTAssertEqual(next.label, "Next month")
        XCTAssertFalse(jumpBack.exists, "the current month needs no way back")

        next.tap()
        XCTAssertNotEqual(header.label, currentHeader)
        XCTAssertTrue(jumpBack.waitForExistence(timeout: 10))
        XCTAssertEqual(jumpBack.label, "Back to current month")
        XCTAssertFalse(app.buttons[dayIdentifier()].exists, "Today's cell is in the other month")
        XCTAssertTrue(app.buttons[dayIdentifier(inMonthOffset: 1, day: 1)].isSelected, "the 1st stands in for a selection outside the month")

        // Away from the current month, switching to Today and back opens Month on the current month again.
        app.mainViewTab(.today).tap()
        XCTAssertTrue(app.mainViewTab(.today).isSelected)
        month.tap()
        XCTAssertTrue(header.waitForExistence(timeout: 10))
        XCTAssertEqual(header.label, currentHeader)
        XCTAssertFalse(jumpBack.exists)
        XCTAssertTrue(app.buttons[dayIdentifier()].isSelected)
        next.tap()
        XCTAssertTrue(jumpBack.waitForExistence(timeout: 10))

        // A swipe on the grid moves a month too: left is forward, right is back.
        let grid = app.descendants(matching: .any)["month-grid"]
        XCTAssertTrue(grid.exists)
        let shownAfterNext = header.label
        grid.swipeLeft()
        XCTAssertTrue(waitForLabel(of: header, toDiffer: shownAfterNext))
        grid.swipeRight()
        XCTAssertTrue(waitForLabel(of: header, toEqual: shownAfterNext))

        previous.tap()
        XCTAssertEqual(header.label, currentHeader)
        XCTAssertFalse(jumpBack.exists)

        previous.tap()
        XCTAssertTrue(jumpBack.waitForExistence(timeout: 10))
        jumpBack.tap()
        XCTAssertEqual(header.label, currentHeader)
        XCTAssertFalse(jumpBack.exists)
        XCTAssertTrue(app.buttons[dayIdentifier()].isSelected)
    }

    func testEveryMonthNameStaysOnOneLineAndTheChevronsStayPutWhilePaging() throws {
        try assertPagingAYearKeepsTheHeaderOnOneLineAndTheChevronsInPlace(textSize: nil)
    }

    /// At this size the longest names no longer fit beside the controls, so they sit below the title.
    /// The title stays at full size, and it does so for every month, not only the long ones.
    func testEveryMonthNameStaysOnOneLineAndTheChevronsStayPutAtLargeText() throws {
        try assertPagingAYearKeepsTheHeaderOnOneLineAndTheChevronsInPlace(textSize: "UICTContentSizeCategoryXXXL")
    }

    private func assertPagingAYearKeepsTheHeaderOnOneLineAndTheChevronsInPlace(textSize: String?) throws {
        let app = launchApp(textSize: textSize)
        app.mainViewTab(.month).tap()
        let header = app.staticTexts["month-header"]
        XCTAssertTrue(header.waitForExistence(timeout: 10))
        let oneLine = header.frame.height  // the current month, at full size
        let next = app.buttons["month-next"]
        let chevronsOrigin = next.frame

        // A year of months passes every long name, with the way back to the current month showing.
        for _ in 0..<12 {
            let shown = header.label
            next.tap()
            XCTAssertTrue(waitForLabel(of: header, toDiffer: shown))
            XCTAssertLessThanOrEqual(header.frame.height, oneLine + 1, "\(header.label) wrapped to a second line")
            XCTAssertEqual(next.frame.minY, chevronsOrigin.minY, accuracy: 1, "the chevrons moved down or up at \(header.label)")
            XCTAssertEqual(next.frame.minX, chevronsOrigin.minX, accuracy: 1, "the chevrons moved sideways at \(header.label)")
        }
    }

    private func waitForLabel(of element: XCUIElement, toDiffer label: String) -> Bool {
        let changed = NSPredicate(format: "label != %@", label)
        return XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: changed, object: element)], timeout: 10) == .completed
    }

    private func waitForLabel(of element: XCUIElement, toEqual label: String) -> Bool {
        let matches = NSPredicate(format: "label == %@", label)
        return XCTWaiter.wait(for: [XCTNSPredicateExpectation(predicate: matches, object: element)], timeout: 10) == .completed
    }

    private func addTask(_ title: String, to app: XCUIApplication) {
        app.buttons["add-item"].tap()
        app.buttons["add-item-task"].tap()
        let field = app.textFields["new-task"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.typeText(title + "\n")
        XCTAssertTrue(app.buttons[title].waitForExistence(timeout: 10))
    }

    private func launchApp(textSize: String? = nil) -> XCUIApplication {
        let app = XCUIApplication()
        if let textSize { app.launchArguments += ["-UIPreferredContentSizeCategoryName", textSize] }
        app.launchEnvironment["KYO_IN_MEMORY_STORE"] = "1"
        app.launch()
        return app
    }
}

/// Today and Month, the two tabs of the main view.
enum MainViewTab: String {
    case today
    case month

    var title: String { rawValue.capitalized }
}

extension XCUIApplication {
    /// A tab of the main view, by its `main-view-…` identifier. The system tab bar sometimes comes up
    /// without the identifier Kyo sets on its tab items (about 1 launch in 4 on iOS 27.2), so a tab
    /// button that has no identifier at all is matched by its title instead.
    func mainViewTab(_ tab: MainViewTab) -> XCUIElement {
        buttons.matching(NSPredicate(
            format: "identifier == %@ OR (identifier == '' AND label == %@)", "main-view-\(tab.rawValue)", tab.title
        )).firstMatch
    }
}
