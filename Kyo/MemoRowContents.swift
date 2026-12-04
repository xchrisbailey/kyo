import SwiftUI

/// What a memo row shows, opened with a tap gesture rather than a `Button`: the row's swipe is a
/// simultaneous gesture, which doesn't cancel a button, so a `Button` would also open the memo when
/// a swipe ends.
struct MemoRowContents: View {
    @Environment(\.theme) private var theme
    let memo: Memo
    let loadThumbnail: (UUID) -> Data?
    let highlight: String
    let snippet: MemoSnippet?
    let canShare: Bool
    let onOpen: () -> Void
    let onShare: () -> Void
    let onDelete: () -> Void
    @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 19
    @ScaledMetric(relativeTo: .body) private var iconWidth: CGFloat = 28
    @ScaledMetric(relativeTo: .body) private var iconHeight: CGFloat = 24

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: MemoPresentation.icon(for: memo))
                .font(.system(size: iconSize, weight: .medium))
                .foregroundStyle(theme.accent)
                .frame(width: iconWidth, height: iconHeight)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(MemoHighlight.attributed(memo.title, matching: highlight, theme: theme))
                    .font(.body)
                    .foregroundStyle(theme.primaryText)
                    .lineLimit(1)
                if let snippet {
                    Text(MemoHighlight.attributed(snippet, theme: theme))
                        .font(.caption)
                        .foregroundStyle(theme.secondaryText)
                        .lineLimit(1)
                } else if memo.transcriptState == .transcribing {
                    HStack(spacing: 6) {
                        ProgressView()
                            .controlSize(.mini)
                        Text("Transcribing…")
                    }
                    .font(.caption)
                    .foregroundStyle(theme.secondaryText)
                } else if let detail = memo.detail {
                    Text(MemoHighlight.attributed(detail, matching: highlight, theme: theme))
                        .font(.caption)
                        .foregroundStyle(theme.secondaryText)
                        .lineLimit(1)
                }
                if !memo.photoIDs.isEmpty {
                    MemoRowThumbnails(photoIDs: memo.photoIDs, load: loadThumbnail)
                        .padding(.top, 3)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 3) {
                Text(MemoPresentation.time(memo.createdAt))
                if memo.kind == .voice {
                    Text(Memo.formattedDuration(memo.duration))
                        .monospacedDigit()
                }
            }
            .font(.caption)
            .foregroundStyle(theme.secondaryText)
            .fixedSize()
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .frame(minHeight: 55)
        .frame(maxWidth: .infinity)
        .background(theme.card)
        .contentShape(Rectangle())
        .onTapGesture(perform: onOpen)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityIdentifier("memo-open-\(memo.id.uuidString)")
        .accessibilityHint("Opens this memo")
        .accessibilityAction { onOpen() }
        .accessibilityActions {
            if canShare {
                Button("Share", action: onShare)
            }
            Button("Delete", action: onDelete)
        }
    }

    /// Kind, title and time, then the duration (Voice memo), the detail line when there is one,
    /// and the photo count. A memo with no title of its own (a Voice memo, a photo-only memo) is
    /// named by its kind, so that's said once.
    private var accessibilityLabel: String {
        let kindName = MemoPresentation.kindName(for: memo)
        var parts = [kindName]
        let isNamedByKind = memo.isPhotoOnly || (memo.kind == .voice && memo.title == Memo.voiceFallbackTitle)
        if !isNamedByKind { parts.append(memo.title) }
        parts.append(MemoPresentation.time(memo.createdAt))
        if memo.kind == .voice { parts.append(Memo.formattedDuration(memo.duration)) }
        if let detail = memo.detail { parts.append(detail) }
        if memo.photoCount > 0 { parts.append(memo.photoCount == 1 ? "1 photo" : "\(memo.photoCount) photos") }
        return parts.joined(separator: ". ")
    }
}
