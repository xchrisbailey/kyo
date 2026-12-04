import SwiftUI

/// Today's memos, newest first.
struct TodayMemosSection: View {
    @Environment(\.theme) private var theme
    @ObservedObject var memoStore: MemoStore
    @ObservedObject var sections: CollapsedSections
    let openAllMemos: () -> Void
    let openMemo: (UUID) -> Void
    let deleteMemo: (Memo) -> Void

    var body: some View {
        TodaySection(
            title: "Memos",
            note: memoStore.sectionSubtitle,
            section: .memos,
            sections: sections,
            linkTitle: memoStore.hasMemos ? "See all" : nil,
            linkAction: openAllMemos
        ) {
            VStack(spacing: 0) {
                if memoStore.memos.isEmpty {
                    Text("Tap + to add a memo")
                        .font(.body)
                        .foregroundStyle(theme.secondaryText)
                        .frame(maxWidth: .infinity, minHeight: 55, alignment: .leading)
                        .padding(.horizontal, 14)
                }
                ForEach(Array(memoStore.memos.enumerated()), id: \.element.id) { index, memo in
                    if index > 0 { RowDivider() }
                    MemoRow(
                        memo: memo,
                        loadThumbnail: { memoStore.thumbnailData(forPhotoID: $0) },
                        loadPhoto: { memoStore.photoData(forPhotoID: $0) },
                        onOpen: { openMemo(memo.id) },
                        onDelete: { deleteMemo(memo) }
                    )
                }
            }
        }
    }
}
