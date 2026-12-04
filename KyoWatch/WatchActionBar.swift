import SwiftUI

struct WatchActionBar: View {
    let openAdd: () -> Void
    @Environment(\.watchPalette) private var palette
    @ScaledMetric(relativeTo: .body) private var glyphSize: CGFloat = 17
    @ScaledMetric(relativeTo: .body) private var targetSide: CGFloat = 44

    var body: some View {
        HStack(spacing: 6) {
            Button(action: openAdd) {
                Image(systemName: "plus")
                    .font(.system(size: glyphSize, weight: .semibold))
                    .foregroundStyle(palette.accent.style)
                    .frame(width: max(44, targetSide), height: max(44, targetSide))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add an item")
            .accessibilityHint("Opens the add preview")
        }
        .padding(2)
        .glassEffect(.regular, in: Capsule())
        .frame(maxWidth: 106)
        .frame(maxWidth: .infinity)
        .padding(.top, 3)
    }
}
