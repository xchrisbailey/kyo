import SwiftUI

/// A row in Today's Memos section: the kind icon, the title, a detail line, up to 4 photo
/// thumbnails and the creation time on the right (with the duration under it for a Voice memo).
/// Tapping opens the memo; swiping or long-pressing deletes it. The long-press menu also has
/// **Share** (above Delete) when the memo has something to share, so a memo can be shared
/// without opening it. The caller confirms before deleting a Voice memo.
struct MemoRow: View {
    @Environment(\.theme) private var theme
    let memo: Memo
    /// A photo's small thumbnail, by photo id.
    let loadThumbnail: (UUID) -> Data?
    /// A photo's stored bytes, read only when the user chooses Share.
    let loadPhoto: (UUID) -> Data?
    let onOpen: () -> Void
    let onDelete: () -> Void
    /// The search the row is a result of: its matches in the title and detail are highlighted.
    var highlight = ""
    /// Shown in place of the detail line when the match is deep in the text.
    var snippet: MemoSnippet?

    @State private var isDeleteRevealed = false
    @State private var shareItems: ShareItems?
    @State private var swipeGuard = SwipeTapGuard()

    private let deleteWidth: CGFloat = 84

    var body: some View {
        ZStack(alignment: .trailing) {
            MemoRowContents(
                memo: memo,
                loadThumbnail: loadThumbnail,
                highlight: highlight,
                snippet: snippet,
                canShare: canShare,
                onOpen: open,
                onShare: share,
                onDelete: onDelete
            )
            .offset(x: isDeleteRevealed ? -deleteWidth : 0)
            .simultaneousGesture(
                DragGesture(minimumDistance: 12)
                    .onChanged { _ in swipeGuard.recordDrag() }
                    .onEnded { value in
                        swipeGuard.recordDrag()
                        guard abs(value.translation.width) > abs(value.translation.height) else { return }
                        if value.translation.width < -40 {
                            withAnimation(.easeOut(duration: 0.2)) { isDeleteRevealed = true }
                        } else if value.translation.width > 40 {
                            withAnimation(.easeOut(duration: 0.2)) { isDeleteRevealed = false }
                        }
                    }
            )

            if isDeleteRevealed {
                Button(action: onDelete) {
                    Label("Delete", systemImage: "trash")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.onDestructive)
                        .frame(width: deleteWidth)
                        .frame(maxHeight: .infinity)
                        .background(theme.destructive)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Delete memo: \(memo.title)")
                .accessibilityHint("Deletes this memo permanently")
                .transition(.identity)
            }
        }
        .clipped()
        .contextMenu {
            if canShare {
                Button("Share", systemImage: "square.and.arrow.up", action: share)
            }
            Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
        }
        // A popover anchored to the row on iPad; a sheet on iPhone.
        .popover(item: $shareItems) { items in
            ShareSheet(items: items) { shareItems = nil }
                .presentationDetents([.medium, .large])
                .presentationCompactAdaptation(.sheet)
        }
    }

    private func open() {
        swipeGuard.tap(onOpen)
    }

    private var canShare: Bool { MemoSharePayload.canShare(memo) }

    /// Reads the photo bytes only now, when the user chooses Share, and opens the share sheet. The
    /// memo is shared as saved, and sharing changes nothing about it.
    private func share() {
        shareItems = ShareItems(MemoSharePayload.make(for: memo, currentText: memo.text, loadPhoto: loadPhoto))
    }
}
