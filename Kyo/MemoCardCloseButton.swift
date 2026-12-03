import SwiftUI

/// Closes an open memo. Its color is the secondary level of the accent the header sets.
struct MemoCardCloseButton: View {
    let onDismiss: () -> Void

    var body: some View {
        Button(action: onDismiss) {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 26))
                .symbolRenderingMode(.hierarchical)
                // The secondary level of the accent the header sets, not a color of its own.
                .foregroundStyle(.secondary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, -9)
        .padding(.trailing, -9)
        .accessibilityLabel("Close memo")
        .accessibilityIdentifier("memo-close")
    }
}
