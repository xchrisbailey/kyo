import SwiftUI

/// A muted line with an optional button and the dismiss control, which turns Show schedule off.
struct SchedulePromptLine: View {
    @Environment(\.theme) private var theme
    let text: String
    var button: String? = nil
    var buttonID: String = ""
    var buttonValue: String? = nil
    var action: () -> Void = {}
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(text)
                .font(.body)
                .foregroundStyle(theme.secondaryText)
            Spacer(minLength: 8)
            if let button {
                Button(action: action) {
                    Text(button)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(theme.accent)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityValue(buttonValue ?? "")
                .accessibilityIdentifier(buttonID)
            }
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(theme.secondaryText)
                    .frame(width: 32, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Hide schedule")
            .accessibilityHint("Turns off Show schedule in Settings")
            .accessibilityIdentifier("schedule-dismiss")
        }
        .frame(maxWidth: .infinity, minHeight: 55, alignment: .leading)
        .padding(.horizontal, 14)
    }
}
