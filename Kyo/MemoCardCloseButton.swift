import SwiftUI

/// Closes an open memo. Its color is the secondary level of the accent the header sets.
struct MemoCardCloseButton: View {
    let onDismiss: () -> Void
    @ScaledMetric(relativeTo: .title2) private var glyphSize: CGFloat = 26
    @ScaledMetric(relativeTo: .title2) private var targetSide: CGFloat = 44

    var body: some View {
        Button(action: onDismiss) {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: glyphSize))
                .symbolRenderingMode(.hierarchical)
                // The secondary level of the accent the header sets, not a color of its own.
                .foregroundStyle(.secondary)
                .frame(width: max(44, targetSide), height: max(44, targetSide))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, -9)
        .padding(.trailing, -9)
        .accessibilityLabel("Close memo")
        .accessibilityIdentifier("memo-close")
    }
}
