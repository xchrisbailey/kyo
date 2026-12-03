import Foundation

/// The four kinds of content a day can hold, in the fixed order Month shows and reads them.
enum MonthKind: String, CaseIterable, Sendable {
    case events
    case tasks
    case habits
    case memos
}
