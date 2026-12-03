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
                unavailable(
                    message: "Kyo needs microphone access to record",
                    showsSettings: true
                )
            case .couldNotRecord:
                unavailable(message: "Kyo couldn't start recording", showsSettings: false)
            case .idle, .starting, .recording, .paused:
                recorder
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

    // MARK: Recording

    private var recorder: some View {
        VStack(spacing: 24) {
            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    if session.phase == .paused {
                        Image(systemName: "pause.fill")
                            .foregroundStyle(theme.warningText)
                            .accessibilityHidden(true)
                        Text("Paused")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(theme.warningText)
                    } else {
                        Circle()
                            .fill(theme.destructive)
                            .frame(width: 9, height: 9)
                            .accessibilityHidden(true)
                    }
                }
                .frame(minHeight: 28)
                Text(Memo.formattedDuration(session.elapsed))
                    .font(.system(size: 64, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .accessibilityLabel("\(session.phase == .paused ? "Paused" : "Recording"), \(Memo.formattedDuration(session.elapsed))")
                if session.isNearCap {
                    Label("Ends in \(Memo.formattedDuration(session.remaining))", systemImage: "exclamationmark.triangle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.onWarning)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(theme.warning, in: Capsule())
                        .accessibilityLabel("Recording ends in \(Int(session.remaining.rounded(.up))) seconds")
                }
            }

            WaveformView(levels: session.levels, isPaused: session.phase != .recording)
                .frame(height: 72)
                .accessibilityHidden(true)

            liveTranscript

            MemoPendingPhotos(
                photos: session.photos,
                onAdd: { photo in session.addPhoto(photo) },
                onRemove: { id in session.removePhoto(id: id) }
            )

            controls
        }
        .frame(maxHeight: .infinity)
    }

    /// The large live transcript, or the note that it will come after recording.
    private var liveTranscript: some View {
        ScrollView {
            Text(liveTranscriptText)
                .font(.title3)
                .foregroundStyle(session.liveTranscript.isEmpty ? theme.secondaryText : theme.primaryText)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel(liveTranscriptAccessibilityLabel)
        }
        .defaultScrollAnchor(.bottom)
        .frame(maxHeight: .infinity)
    }

    private var liveTranscriptText: String {
        switch session.liveStatus {
        case .unavailable: "Transcript will appear after recording"
        case .starting, .listening: session.liveTranscript.isEmpty ? "Listening…" : session.liveTranscript
        }
    }

    private var liveTranscriptAccessibilityLabel: String {
        session.liveTranscript.isEmpty ? liveTranscriptText : "Live transcript: \(session.liveTranscript)"
    }

    /// One row while every label fits on one line, and a stack of full-width buttons when they don't:
    /// three buttons while paused, or a larger text size, would otherwise break words apart.
    private var controls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) { controlButtons }
            VStack(spacing: 10) { controlButtons }
                .buttonSizing(.flexible)
        }
        .controlSize(.large)
    }

    // Each button names its tint, since a theme with no control tint would leave iOS's blue, and its
    // label color, which the screen's text color would otherwise replace. That label color has to
    // give way when disabled, or the button would still look live.
    @ViewBuilder
    private var controlButtons: some View {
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

    // MARK: Unavailable

    private func unavailable(message: String, showsSettings: Bool) -> some View {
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
            Button("Close", action: onFinish)
                .buttonStyle(.bordered)
                .foregroundStyle(.tint)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Recent input levels as bars, newest at the right. Empty slots on the left stay flat.
private struct WaveformView: View {
    @Environment(\.theme) private var theme
    let levels: [Float]
    let isPaused: Bool

    var body: some View {
        let padded = Array(repeating: Float(0), count: max(0, VoiceRecordingSession.waveformLength - levels.count)) + levels
        GeometryReader { geometry in
            HStack(alignment: .center, spacing: 3) {
                ForEach(Array(padded.enumerated()), id: \.offset) { _, level in
                    Capsule()
                        .fill((isPaused ? theme.secondaryText : theme.accent).opacity(0.35 + 0.65 * Double(level)))
                        .frame(height: max(4, geometry.size.height * CGFloat(level)))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
