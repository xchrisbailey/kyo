import SwiftUI

/// The top of an open memo: kind · time (· duration) with the close button, then the title. A Voice
/// memo's title is a field the user can rename it in.
struct MemoCardHeader: View {
    @Environment(\.theme) private var theme
    let memo: Memo
    let isReadOnly: Bool
    /// A Written memo's current text, which its title is taken from.
    let text: String
    @Binding var title: String
    var isTitleFocused: FocusState<Bool>.Binding
    let onDismiss: () -> Void
    @ScaledMetric(relativeTo: .title) private var titleSize: CGFloat = 30

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // The header line shares the close button's row while it fits there on one line. At a
            // larger text size it moves underneath, where it has the full width.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) {
                    headerIcon
                    Text(headerLine)
                    Spacer()
                    MemoCardCloseButton(onDismiss: onDismiss)
                }
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        headerIcon
                        Spacer()
                        MemoCardCloseButton(onDismiss: onDismiss)
                    }
                    Text(headerLine)
                }
            }
            .font(.footnote.weight(.medium))
            .foregroundStyle(theme.accent)
            .padding(.top, 14)

            if memo.kind == .voice && !isReadOnly {
                TextField(Memo.voiceFallbackTitle, text: $title)
                    .font(.system(size: titleSize, weight: .bold))
                    .tracking(-0.8)
                    .focused(isTitleFocused)
                    .submitLabel(.done)
                    .accessibilityLabel("Title")
                    .accessibilityAddTraits(.isHeader)
            } else {
                let writtenTitle = isReadOnly || memo.kind == .voice ? memo.title : Memo.title(ofWrittenText: text, photoCount: memo.photoCount)
                Text(writtenTitle.isEmpty ? "Untitled" : writtenTitle)
                    .font(.system(size: titleSize, weight: .bold))
                    .tracking(-0.8)
                    .foregroundStyle(writtenTitle.isEmpty ? theme.secondaryText : theme.primaryText)
                    .lineLimit(2)
                    .accessibilityAddTraits(.isHeader)
            }
        }
    }

    private var headerIcon: some View {
        Image(systemName: MemoPresentation.icon(for: memo))
            .accessibilityHidden(true)
    }

    /// "Written memo · 9:41 AM", "Voice memo · 9:41 AM · 0:42", or "Photo memo · 9:41 AM".
    private var headerLine: String {
        var parts = [MemoPresentation.kindName(for: memo), MemoPresentation.time(memo.createdAt)]
        if memo.kind == .voice { parts.append(Memo.formattedDuration(memo.duration)) }
        return parts.joined(separator: " · ")
    }
}
