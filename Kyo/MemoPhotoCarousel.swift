import Bedrock
import SwiftUI

/// An open memo's photo carousel: each photo larger, removable, then the add slot while the
/// memo has fewer than 4.
struct MemoPhotoCarousel: View {
    @Environment(\.theme) private var theme
    let photoIDs: [UUID]
    let loadThumbnail: (UUID) -> Data?
    let loadPhoto: (UUID) -> Data?
    let onAdd: (StoredPhoto) -> Void
    let onRemove: (UUID) -> Void
    var isReadOnly: Bool = false

    private let tile: CGFloat = 150
    @ScaledMetric(relativeTo: .title2) private var addGlyphSize: CGFloat = 24

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(photoIDs.enumerated(), id: \.element) { index, id in
                    CarouselPhoto(
                        photoID: id,
                        position: index + 1,
                        count: photoIDs.count,
                        size: tile,
                        loadThumbnail: loadThumbnail,
                        loadPhoto: loadPhoto,
                        onRemove: { onRemove(id) },
                        isReadOnly: isReadOnly
                    )
                }
                if !isReadOnly && photoIDs.count < Memo.maximumPhotos {
                    MemoPhotoMenu(remaining: Memo.maximumPhotos - photoIDs.count, onAdd: onAdd) {
                        VStack(spacing: 6) {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: addGlyphSize))
                            Text("Add photo")
                                .font(.footnote.weight(.semibold))
                        }
                        .foregroundStyle(theme.accent)
                        .padding(.horizontal, Space.s2)
                        // A square like the photos, until a larger text size needs more room for the label.
                        .frame(minWidth: tile, minHeight: tile)
                        .background(theme.accent.opacity(0.10), in: .rect(cornerRadius: Radius.lg))
                        .overlay {
                            RoundedRectangle(cornerRadius: Radius.lg)
                                .strokeBorder(theme.accent.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                        }
                        .contentShape(.rect(cornerRadius: Radius.lg))
                    }
                    .accessibilityLabel("Add photo")
                    .accessibilityHint("Take a photo or choose from your library")
                }
            }
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
        // The remove buttons reach past a tile's corner.
        .scrollClipDisabled()
    }
}
