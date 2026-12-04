import SwiftUI

/// **Discard**, **Resume** while paused, and **Stop**. Each button names its tint, since a theme with no
/// control tint would leave iOS's blue, and its label color, which the screen's text color would
/// otherwise replace. That label color has to give way when disabled, or the button would still look live.
struct VoiceRecorderControlButtons: View {
    @Environment(\.theme) private var theme
    @ObservedObject var session: VoiceRecordingSession

    var body: some View {
        Button(role: .destructive) {
            session.discard()
        } label: {
            controlLabel("Discard", systemImage: "trash")
        }
        .buttonStyle(.bordered)
        .tint(theme.destructive)
        .foregroundStyle(session.isActive ? theme.destructiveText : theme.tertiaryText)
        .disabled(!session.isActive)
        .accessibilityHint("Throws this recording away")
        .accessibilityIdentifier("recorder-discard")

        if session.phase == .paused {
            Button {
                Task { await session.resume() }
            } label: {
                controlLabel("Resume", systemImage: "mic.fill")
            }
            .buttonStyle(.bordered)
            .tint(theme.accent)
            .foregroundStyle(theme.accent)
            .accessibilityIdentifier("recorder-resume")
        }

        Button {
            session.stop()
        } label: {
            controlLabel("Stop", systemImage: "stop.fill")
        }
        .buttonStyle(.borderedProminent)
        .tint(theme.destructive)
        .foregroundStyle(session.isActive ? theme.onDestructive : theme.tertiaryText)
        .disabled(!session.isActive)
        .accessibilityHint("Saves this recording as a voice memo")
        .accessibilityIdentifier("recorder-stop")
    }

    private func controlLabel(_ title: LocalizedStringKey, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.body.weight(.semibold))
    }
}
