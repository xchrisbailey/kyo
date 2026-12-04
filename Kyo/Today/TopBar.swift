import SwiftUI

/// The wordmark and Settings, which sit above both Today and Month.
struct TopBar: View {
    @Environment(\.theme) private var theme
    let openSettings: () -> Void
    @ScaledMetric(relativeTo: .body) private var targetSide: CGFloat = 44

    var body: some View {
        HStack {
            Text("kyo")
                .font(.system(.headline, design: .rounded, weight: .semibold))
                .tracking(-0.4)
                .foregroundStyle(theme.secondaryText)
                .accessibilityLabel("Kyo")
            Spacer()
            Button(action: openSettings) {
                Image(systemName: "gearshape")
                    .font(.body)
                    .foregroundStyle(theme.secondaryText)
                    .frame(width: max(44, targetSide), height: max(44, targetSide))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // The 44pt tap target overhangs the wordmark's line and the edge, not the layout.
            .padding(.vertical, -13)
            .padding(.trailing, -12)
            .accessibilityLabel("Settings")
            .accessibilityHint("Opens Settings")
            .accessibilityIdentifier("settings-button")
        }
    }
}
