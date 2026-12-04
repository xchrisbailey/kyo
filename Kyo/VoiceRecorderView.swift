import SwiftUI
import UIKit

/// The full-screen recorder behind **+ > Voice memo**: the elapsed time and a waveform, with
/// **Discard** (saves nothing) and **Stop** (saves). Shows the 10-minute cap warning, **Paused**
/// with **Resume** and **Stop** after an interruption, and the denied-microphone state. Up to 4
/// photos can be attached while recording; they're saved with the memo on **Stop**.
struct VoiceRecorderView: View {
    @Environment(\.theme) private var theme
    @ObservedObject var session: VoiceRecordingSession
    var projects: [Project] = []
    var initialProjectID: UUID? = nil
    let onFinish: () -> Void

    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Text("Voice memo")
                    .headerStyle(.navigationTitle)
                    .foregroundStyle(theme.secondaryText)
                Spacer()
            }
            .accessibilityAddTraits(.isHeader)

            MemoProjectPicker(projects: projects, projectID: Binding(
                get: { session.projectID },
                set: { session.selectProject($0) }
            ))
            switch session.phase {
            case .microphoneDenied:
                VoiceRecorderUnavailable(
                    message: "Kyo needs microphone access to record",
                    showsSettings: true,
                    onClose: onFinish
                )
            case .couldNotRecord:
                VoiceRecorderUnavailable(message: "Kyo couldn't start recording", showsSettings: false, onClose: onFinish)
            case .idle, .starting, .recording, .paused:
                VoiceRecorderPanel(session: session)
            }
        }
        .padding(24)
        .frame(maxWidth: 680)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .themedText()
        .background(theme.screenBackground.ignoresSafeArea())
        .interactiveDismissDisabled()
        .task {
            session.selectProject(initialProjectID)
            await session.begin()
            while !Task.isCancelled {
                session.tick()
                try? await Task.sleep(for: .milliseconds(100))
            }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            session.tick()
            // Back from Settings with access allowed: start recording.
            if session.phase == .microphoneDenied {
                Task { await session.begin() }
            }
        }
        // A tap at the first moment of recording; resuming from Paused has none.
        .sensoryFeedback(.impact(weight: .medium), trigger: session.phase) { oldPhase, phase in
            oldPhase == .starting && phase == .recording
        }
        // A warning when the 10-minute cap ended the recording.
        .sensoryFeedback(.warning, trigger: session.outcome) { _, outcome in
            if case .saved(_, reachedCap: true) = outcome { true } else { false }
        }
        .onChange(of: session.outcome) { _, outcome in
            guard outcome != nil else { return }
            onFinish()
        }
        .onDisappear {
            // Never lose a recording that's still running.
            if session.isActive { session.stop() }
        }
    }
}
