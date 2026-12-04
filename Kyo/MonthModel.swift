import Combine
import Foundation
import Observation

/// The month Month shows: its grid, each day's marks, which day is Today and which is selected,
/// and the selected day's Day summary. The view reads only this; each kind's content arrives
/// through a `MonthContentSource`.
@MainActor
@Observable
final class MonthModel {
    typealias Sleep = @MainActor (TimeInterval) async throws -> Void

    private(set) var shownMonth: Date
    /// The day the user last chose, which may lie outside the shown month.
    private var chosenDay: Date
    private(set) var today: Date
    /// What each source reported for the shown month's days.
    private var contents: [Date: [MonthKind: MonthKindDay]] = [:]

    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let calendarProvider: () -> Calendar
    @ObservationIgnored private var previousCalendar: Calendar
    private var calendar: Calendar {
        var calendar = calendarProvider()
        calendar.locale = locale
        return calendar
    }
    @ObservationIgnored private let locale: Locale
    @ObservationIgnored private let sources: [any MonthContentSource]
    @ObservationIgnored private let sleep: Sleep
    // Sources still signal through Combine; each store's own migration swaps how its `changes` fires.
    @ObservationIgnored private var subscriptions = Set<AnyCancellable>()

    init(
        now: @escaping () -> Date = Date.init,
        calendar: Calendar = .autoupdatingCurrent,
        calendarProvider: (() -> Calendar)? = nil,
        locale: Locale = .current,
        sources: [any MonthContentSource] = [],
        sleep: @escaping Sleep = { seconds in try await Task.sleep(for: .seconds(seconds)) }
    ) {
        let providedCalendar = calendar
        var calendar = calendarProvider?() ?? calendar
        calendar.locale = locale
        let today = calendar.startOfDay(for: now())
        self.now = now
        self.calendarProvider = calendarProvider ?? { providedCalendar }
        self.previousCalendar = Self.snapshot(calendar)
        self.locale = locale
        self.sources = sources
        self.sleep = sleep
        self.today = today
        self.chosenDay = today
        self.shownMonth = Self.startOfMonth(containing: today, in: calendar)
        for source in sources {
            source.changes
                .sink { [weak self] in self?.refresh() }
                .store(in: &subscriptions)
        }
        refresh()
    }

    // MARK: What the view shows

    /// "October 2026".
    var headerText: String {
        shownMonth.formatted(format.year().month(.wide))
    }

    /// The header text of every month in the shown month's year. The view sizes the header to the
    /// widest of them, so its layout doesn't depend on which month is shown.
    var headerTextsInShownYear: [String] {
        let calendar = calendar
        guard let year = calendar.dateInterval(of: .year, for: shownMonth),
              let months = calendar.range(of: .month, in: .year, for: shownMonth)
        else { return [headerText] }
        return (0..<months.count).compactMap { offset in
            calendar.date(byAdding: .month, value: offset, to: year.start)?.formatted(format.year().month(.wide))
        }
    }

    /// Whether the shown month holds Today. When it doesn't, Month offers a way back.
    var isShowingCurrentMonth: Bool {
        shownMonth == Self.startOfMonth(containing: today, in: calendar)
    }

    /// The day the Day summary describes: the user's choice while the shown month holds it, otherwise
    /// the shown month's 1st. Moving between months never changes the choice itself.
    var selectedDay: Date {
        calendar.isDate(chosenDay, equalTo: shownMonth, toGranularity: .month) ? chosenDay : shownMonth
    }

    /// The weekday row, starting at the locale's first weekday.
    var weekdayTitles: [String] {
        let symbols = calendar.shortWeekdaySymbols
        return (0..<7).map { symbols[(calendar.firstWeekday - 1 + $0) % 7] }
    }

    var weeks: [MonthWeek] {
        let leading = (calendar.component(.weekday, from: shownMonth) - calendar.firstWeekday + 7) % 7
        let days = daysOfShownMonth
        let selected = selectedDay
        var cells = (0..<leading).map { MonthCell(id: $0, day: nil) }
        cells += days.enumerated().map { MonthCell(id: leading + $0.offset, day: makeDay($0.element, number: $0.offset + 1, selected: selected)) }
        while cells.count % 7 != 0 { cells.append(MonthCell(id: cells.count, day: nil)) }
        return stride(from: 0, to: cells.count, by: 7).map { MonthWeek(id: $0 / 7, cells: Array(cells[$0..<$0 + 7])) }
    }

    var selectedSummary: MonthDaySummary {
        let content = contents[selectedDay] ?? [:]
        let sections = MonthKind.allCases.compactMap { kind -> MonthSummarySection? in
            guard let rows = content[kind]?.rows, !rows.isEmpty else { return nil }
            return MonthSummarySection(kind: kind, rows: rows)
        }
        return MonthDaySummary(
            title: selectedDay.formatted(format.weekday(.wide).month(.wide).day()),
            accessibilityTitle: selectedDay.formatted(format.weekday(.wide).month(.wide).day().year()),
            sections: sections
        )
    }

    // MARK: Changing what's shown

    /// Selects `day` if the shown month holds it. A cell outside the month can't be selected.
    func select(_ day: Date) {
        let start = synchronizeCalendar().startOfDay(for: day)
        guard daysOfShownMonth.contains(start) else { return }
        chosenDay = start
    }

    func showPreviousMonth() { showMonth(offsetBy: -1) }

    func showNextMonth() { showMonth(offsetBy: 1) }

    /// Shows the current month with Today selected, as Month opens each time and as the jump-back control does.
    func showCurrentMonth() {
        let calendar = synchronizeCalendar()
        let today = calendar.startOfDay(for: now())
        shownMonth = Self.startOfMonth(containing: today, in: calendar)
        chosenDay = today
        refresh()
    }

    /// Refreshes now, then again at every local midnight until cancelled, so Today's highlight moves with
    /// the day and the days Month can fill are judged against the new Today.
    func refreshAtEachDayBoundary() async {
        while !Task.isCancelled {
            refresh()
            let today = calendar.startOfDay(for: now())
            guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) else { return }
            do {
                try await sleep(max(1, tomorrow.timeIntervalSince(now())))
            } catch {
                return
            }
        }
    }

    /// Asks every source again about the shown month's days.
    func refresh() {
        let calendar = synchronizeCalendar()
        today = calendar.startOfDay(for: now())
        let days = daysOfShownMonth
        let shown = Set(days)
        var result: [Date: [MonthKind: MonthKindDay]] = [:]
        for source in sources {
            for (day, content) in source.content(on: days, calendar: calendar) where shown.contains(day) {
                if day > today && source.kind != .events {
                    // Planned work can appear ahead; recorded completions cannot.
                    guard source.kind == .tasks else { continue }
                    let planned = content.rows.filter { $0.kind == .task(isComplete: false) }
                    guard !planned.isEmpty else { continue }
                    result[day, default: [:]][source.kind] = MonthKindDay(
                        mark: .hollow,
                        phrase: MonthKindDay.countPhrase(planned.count, one: "task planned", other: "tasks planned"),
                        rows: planned
                    )
                } else {
                    result[day, default: [:]][source.kind] = content
                }
            }
        }
        contents = result
    }

    private func showMonth(offsetBy months: Int) {
        let calendar = synchronizeCalendar()
        guard let month = calendar.date(byAdding: .month, value: months, to: shownMonth) else { return }
        shownMonth = Self.startOfMonth(containing: month, in: calendar)
        refresh()
    }

    /// Freeze the old zone before reading a new one: an autoupdating calendar cannot serve
    /// as the reference for preserving the civil day the user selected.
    private static func snapshot(_ calendar: Calendar) -> Calendar {
        var snapshot = Calendar(identifier: calendar.identifier)
        snapshot.timeZone = calendar.timeZone
        snapshot.locale = calendar.locale
        snapshot.firstWeekday = calendar.firstWeekday
        snapshot.minimumDaysInFirstWeek = calendar.minimumDaysInFirstWeek
        return snapshot
    }

    private func synchronizeCalendar() -> Calendar {
        let calendar = calendar
        if calendar.timeZone != previousCalendar.timeZone {
            let shown = previousCalendar.dateComponents([.era, .year, .month], from: shownMonth)
            let chosen = previousCalendar.dateComponents([.era, .year, .month, .day], from: chosenDay)
            shownMonth = calendar.date(from: shown) ?? shownMonth
            chosenDay = calendar.date(from: chosen) ?? chosenDay
        }
        previousCalendar = Self.snapshot(calendar)
        return calendar
    }

    // MARK: Building days

    private var format: Date.FormatStyle {
        Date.FormatStyle(date: .omitted, time: .omitted, locale: locale, calendar: calendar, timeZone: calendar.timeZone)
    }

    private var daysOfShownMonth: [Date] {
        let count = calendar.range(of: .day, in: .month, for: shownMonth)?.count ?? 0
        return (0..<count).compactMap { calendar.date(byAdding: .day, value: $0, to: shownMonth) }
    }

    private func makeDay(_ date: Date, number: Int, selected: Date) -> MonthDay {
        let content = contents[date] ?? [:]
        let isToday = date == today
        let parts = [date.formatted(format.weekday(.wide).month(.wide).day())]
            + (isToday ? ["Today"] : [])
            + MonthKind.allCases.compactMap { content[$0]?.phrase }
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return MonthDay(
            date: date,
            number: number,
            identifier: String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0),
            isToday: isToday,
            isSelected: date == selected,
            marks: MonthKind.allCases.map { content[$0]?.mark ?? .empty },
            accessibilityLabel: parts.joined(separator: ", ")
        )
    }

    private static func startOfMonth(containing date: Date, in calendar: Calendar) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
    }
}
