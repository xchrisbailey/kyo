import SwiftUI
import UIKit

/// The recorder when it can't record: why, **Open Settings** when microphone access is off, and **Close**.
struct VoiceRecorderUnavailable: View {
    @Environment(\.theme) private var theme
    let message: String
    let showsSettings: Bool
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer(minLength: 0)
            Image(systemName: "mic.slash")
                .font(.system(size: 44))
                .foregroundStyle(theme.secondaryText)
                .accessibilityHidden(true)
            Text(message)
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
            if showsSettings {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.accent)
                .foregroundStyle(theme.onAccentText)
            }
            // A bordered button's label is the tint, which the screen's text color would replace.
            Button("Close", action: onClose)
                .buttonStyle(.bordered)
                .foregroundStyle(.tint)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
    }
}
