import SwiftUI

/// One row while every label fits on one line, and a stack of full-width buttons when they don't:
/// three buttons while paused, or a larger text size, would otherwise break words apart.
struct VoiceRecorderControls: View {
    @ObservedObject var session: VoiceRecordingSession

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) { VoiceRecorderControlButtons(session: session) }
            VStack(spacing: 10) { VoiceRecorderControlButtons(session: session) }
                .buttonSizing(.flexible)
        }
        .controlSize(.large)
    }
}
