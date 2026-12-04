import SwiftUI

/// A thumbnail with a button that removes it.
struct RemovableMemoPhoto: View {
    @Environment(\.theme) private var theme
    let photoID: UUID
    let position: Int
    let size: CGFloat
    let load: (UUID) -> Data?
    let onRemove: () -> Void
    @ScaledMetric(relativeTo: .title3) private var glyphSize: CGFloat = 20
    @ScaledMetric(relativeTo: .title3) private var targetSide: CGFloat = 44

    var body: some View {
        MemoPhotoThumbnail(photoID: photoID, size: size, load: load)
            .overlay(alignment: .topTrailing) {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: glyphSize))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(theme.onScrim, theme.scrim)
                        .frame(width: max(44, targetSide), height: max(44, targetSide), alignment: .topTrailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.top, -6)
                .padding(.trailing, -6)
                .accessibilityLabel("Remove photo \(position)")
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Photo \(position)")
    }
}
