import SwiftUI

/// A Voice memo's Transcript: Transcribing…, No transcript with **Try again**, or the editable Transcript.
struct MemoTranscriptArea: View {
    @Environment(\.theme) private var theme
    let state: Memo.TranscriptState
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    let onRetry: () -> Void

    var body: some View {
        switch state {
        case .transcribing:
            HStack(spacing: 10) {
                ProgressView()
                Text("Transcribing…")
                    .foregroundStyle(theme.secondaryText)
            }
            .frame(maxWidth: .infinity, minHeight: 80, alignment: .leading)
            .accessibilityElement(children: .combine)
        case .noTranscript:
            VStack(alignment: .leading, spacing: 12) {
                Text("No transcript")
                    .foregroundStyle(theme.secondaryText)
                Button(action: onRetry) {
                    Label("Try again", systemImage: "arrow.clockwise")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.accent)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .background(theme.accent.opacity(0.12), in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityHint("Transcribes this recording again")
            }
            .frame(maxWidth: .infinity, minHeight: 80, alignment: .leading)
        case .transcribed:
            TextField("Transcript", text: $text, axis: .vertical)
                .font(.body)
                .lineLimit(6...)
                .focused(isFocused)
                .padding(14)
                .frame(maxWidth: .infinity, minHeight: 160, alignment: .topLeading)
                .background(theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityLabel("Transcript")
        }
    }
}
