import Combine
import Foundation

/// Where one kind's content comes from. Month asks every source about the days it shows and asks
/// again whenever `changes` fires, so a source owns its kind's rules and Month owns the layout.
@MainActor
protocol MonthContentSource {
    var kind: MonthKind { get }
    /// Fires when what the source would answer has changed.
    var changes: AnyPublisher<Void, Never> { get }
    /// What the kind holds on each of `days` (each a start of day). A day it holds nothing on can be left out.
    func content(on days: [Date]) -> [Date: MonthKindDay]
    /// Month's current calendar defines every requested day boundary and returned key.
    func content(on days: [Date], calendar: Calendar) -> [Date: MonthKindDay]
}

extension MonthContentSource {
    func content(on days: [Date], calendar: Calendar) -> [Date: MonthKindDay] {
        content(on: days)
    }
}
