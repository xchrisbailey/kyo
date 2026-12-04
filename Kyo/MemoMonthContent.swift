import Combine
import Foundation
import Observation

/// What Month shows for memos: a mark on each day that has one, and the day's memos as rows that open the memo.
@MainActor
final class MemoMonthContent: MonthContentSource {
    let kind = MonthKind.memos
    /// Fires after every change to the saved memos.
    let changes: AnyPublisher<Void, Never>

    private let store: MemoStore
    private let changeSubject = PassthroughSubject<Void, Never>()

    init(store: MemoStore) {
        self.store = store
        changes = changeSubject.eraseToAnyPublisher()
        observeRevision()
    }

    /// Every re-read of the saved memos bumps the store's revision, and each bump is one change for
    /// Month, told once it's stored. Tracking is one-shot, so each change tracks the next.
    private func observeRevision() {
        withObservationTracking(options: .didSet) {
            _ = store.revision
        } onChange: { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.changeSubject.send()
                self.observeRevision()
            }
        }
    }

    func content(on days: [Date]) -> [Date: MonthKindDay] {
        guard let first = days.min(), let last = days.max() else { return [:] }
        return Dictionary(uniqueKeysWithValues: store.daysWithMemos(from: first, through: last).map { day in
            (day, content(for: store.memos(on: day)))
        })
    }

    func content(on days: [Date], calendar: Calendar) -> [Date: MonthKindDay] {
        guard let first = days.min(), let last = days.max() else { return [:] }
        return Dictionary(uniqueKeysWithValues: store.daysWithMemos(from: first, through: last, calendar: calendar).map { day in
            (day, content(for: store.memos(on: day, calendar: calendar)))
        })
    }

    private func content(for memos: [Memo]) -> MonthKindDay {
        MonthKindDay(
            mark: .filled,
            phrase: MonthKindDay.countPhrase(memos.count, one: "memo", other: "memos"),
            rows: memos.map { MonthSummaryRow(id: "memo-\($0.id.uuidString)", text: $0.title, kind: .memo($0.id)) }
        )
    }
}
