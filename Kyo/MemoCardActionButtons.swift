import SwiftUI

/// An open memo's actions: Share when there's something to share, then Memo → Task and Delete unless
/// the memo is read-only.
struct MemoCardActionButtons: View {
    @Environment(\.theme) private var theme
    let canShare: Bool
    let isReadOnly: Bool
    let onShare: () -> Void
    let onMakeTasks: () -> Void
    let onDelete: () -> Void

    var body: some View {
        if canShare {
            Button(action: onShare) {
                Label("Share", systemImage: "square.and.arrow.up")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.accent)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 44)
                    .background(theme.accent.opacity(0.12), in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Shares this memo's text and photos")
        }

        if !isReadOnly {
            Button(action: onMakeTasks) {
                Label("Memo → Task", systemImage: "checklist")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.accent)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 44)
                    .background(theme.accent.opacity(0.12), in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("memo-to-task")
            .accessibilityHint("Turns this memo into tasks on Today")

            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.destructiveText)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 44)
                    .background(theme.destructive.opacity(0.12), in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("memo-delete")
            .accessibilityLabel("Delete memo")
            .accessibilityHint("Deletes this memo permanently")
        }
    }
}
