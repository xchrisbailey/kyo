import SwiftUI

/// The recorder while it can record: Recording or **Paused** with the elapsed time and the cap warning,
/// the waveform, the live transcript, the photos being attached, and the controls.
struct VoiceRecorderPanel: View {
    @Environment(\.theme) private var theme
    let session: VoiceRecordingSession
    @ScaledMetric(relativeTo: .largeTitle) private var elapsedSize: CGFloat = 64

    var body: some View {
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
                    .font(.system(size: elapsedSize, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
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

            VoiceRecorderLiveTranscript(session: session)

            MemoPendingPhotos(
                photos: session.photos,
                onAdd: { photo in session.addPhoto(photo) },
                onRemove: { id in session.removePhoto(id: id) }
            )

            VoiceRecorderControls(session: session)
        }
        .frame(maxHeight: .infinity)
    }
}
