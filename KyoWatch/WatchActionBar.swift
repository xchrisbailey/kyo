import SwiftUI

struct WatchActionBar: View {
    let openAdd: () -> Void
    @Environment(\.watchPalette) private var palette

    var body: some View {
        HStack(spacing: 6) {
            Button(action: openAdd) {
                Image(systemName: "plus")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(palette.accent.style)
                    .frame(width: 44, height: 44)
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
