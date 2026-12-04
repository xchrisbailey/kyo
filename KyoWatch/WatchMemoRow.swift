import SwiftUI

struct WatchMemoRow: View {
    let memo: WatchListedMemo
    @Environment(\.watchPalette) private var palette
    @ScaledMetric(relativeTo: .footnote) private var iconSize: CGFloat = 14
    @ScaledMetric(relativeTo: .footnote) private var iconWidth: CGFloat = 16

    var body: some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: memo.isPhotoOnly ? "photo" : (memo.isVoice ? "waveform" : "text.alignleft"))
                .font(.system(size: iconSize, weight: .medium))
                .foregroundStyle(palette.accent.style)
                .frame(width: iconWidth)
                .padding(.top, 2)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(memo.title)
                    .font(.system(.footnote, weight: .medium))
                    .fixedSize(horizontal: false, vertical: true)
                Text(memo.detailLine())
                    .font(.caption2)
                    .foregroundStyle(palette.secondaryText.style)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 7)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(memo.accessibilityLabel())
    }
}
