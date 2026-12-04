import SwiftUI

/// The large live transcript, or the note that it will come after recording.
struct VoiceRecorderLiveTranscript: View {
    @Environment(\.theme) private var theme
    @ObservedObject var session: VoiceRecordingSession

    var body: some View {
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
}
