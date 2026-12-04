import SwiftUI

/// The wordmark and Settings, which sit above both Today and Month.
struct TopBar: View {
    @Environment(\.theme) private var theme
    let openSettings: () -> Void

    var body: some View {
        HStack {
            Text("kyo")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .tracking(-0.4)
                .foregroundStyle(theme.secondaryText)
                .accessibilityLabel("Kyo")
            Spacer()
            Button(action: openSettings) {
                Image(systemName: "gearshape")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(theme.secondaryText)
                    .frame(width: 44, height: 44)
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
