import SwiftUI

/// The **Record** button, then today's memos newest first, with recordings the phone hasn't
/// confirmed shown as waiting. Rows aren't tappable: the Watch has no memo detail, playback,
/// editing or deleting.
struct WatchMemoSection: View {
    let memos: [WatchListedMemo]
    let hasSynced: Bool
    /// False until the recording session exists.
    let canRecord: Bool
    @ObservedObject var sections: CollapsedSections
    let onRecord: () -> Void
    @Environment(\.watchPalette) private var palette

    var body: some View {
        WatchSectionHeader(
            title: "Memos",
            section: .memos,
            sections: sections,
            count: WatchCollapsedCount.memos(memos.count)
        )
        .listRow(top: 8, bottom: 5)

        if !sections.isCollapsed(.memos) {
            Button(action: onRecord) {
                Label("Record", systemImage: "mic.fill")
                    .font(.footnote.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .solidFill(.destructive)
            .disabled(!canRecord)
            .accessibilityHint("Records a voice memo")
            .accessibilityIdentifier("memo-record")
            .listRow(top: 0, bottom: 5)

            if memos.isEmpty {
                WatchEmptyRow(text: hasSynced ? "No memos today" : "Open Kyo on iPhone to sync memos")
            } else {
                ForEach(Array(memos.enumerated()), id: \.element.id) { index, memo in
                    WatchMemoRow(memo: memo)
                        .padding(.horizontal, 9)
                        .overlay(alignment: .top) {
                            if index > 0 { WatchRowDivider().padding(.horizontal, 9) }
                        }
                        .listRow(background: WatchTaskRowBackground(position: .position(index: index, count: memos.count)))
                }
                if !hasSynced {
                    Text("Open Kyo on iPhone to sync memos")
                        .font(.caption2)
                        .foregroundStyle(palette.secondaryText.style)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .listRow(top: 5, bottom: 0)
                }
            }
        }
    }
}
