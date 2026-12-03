import Foundation

/// What a kind's slot shows: planned tasks and unchecked habits are hollow.
enum MonthMark: Equatable, Sendable {
    case empty
    case filled
    case hollow
    case mixed
}
