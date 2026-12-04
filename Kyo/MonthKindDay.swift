import Foundation

/// What one kind holds on one day: its mark, the phrase a day cell reads aloud for it (such as
/// "2 events"), and its Day summary rows.
struct MonthKindDay: Equatable, Sendable {
    var mark: MonthMark
    var phrase: String?
    var rows: [MonthSummaryRow]

    init(mark: MonthMark = .empty, phrase: String? = nil, rows: [MonthSummaryRow] = []) {
        self.mark = mark
        self.phrase = phrase
        self.rows = rows
    }

    /// "1 event" or "3 events": the count with whichever noun fits it.
    static func countPhrase(_ count: Int, one singular: String, other plural: String) -> String {
        count == 1 ? "1 \(singular)" : "\(count) \(plural)"
    }
}
