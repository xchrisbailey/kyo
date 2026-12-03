import Foundation

struct MonthSummarySection: Identifiable, Equatable {
    let kind: MonthKind
    let rows: [MonthSummaryRow]

    var id: MonthKind { kind }
}
