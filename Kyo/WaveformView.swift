import SwiftUI

/// Recent input levels as bars, newest at the right. Empty slots on the left stay flat.
struct WaveformView: View {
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
