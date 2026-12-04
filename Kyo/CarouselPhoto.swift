import Bedrock
import SwiftUI
import UIKit

struct CarouselPhoto: View {
    @Environment(\.theme) private var theme
    let photoID: UUID
    let position: Int
    let count: Int
    let size: CGFloat
    let loadThumbnail: (UUID) -> Data?
    let loadPhoto: (UUID) -> Data?
    let onRemove: () -> Void
    var isReadOnly: Bool = false

    @State private var image: UIImage?
    @Environment(\.displayScale) private var displayScale
    @ScaledMetric(relativeTo: .title2) private var removeGlyphSize: CGFloat = 24
    @ScaledMetric(relativeTo: .title2) private var removeTargetSide: CGFloat = 44

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                theme.secondaryText.opacity(0.15)
            }
        }
        .frame(width: size, height: size)
        .clipShape(.rect(cornerRadius: Radius.lg))
        .overlay(alignment: .topTrailing) {
            if !isReadOnly {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: removeGlyphSize))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(theme.onScrim, theme.scrim)
                        .frame(width: max(44, removeTargetSide), height: max(44, removeTargetSide), alignment: .center)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove photo \(position)")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Photo \(position) of \(count)")
        .task(id: photoID) { await loadImage() }
    }

    /// The thumbnail at once, then the larger image from the stored photo.
    private func loadImage() async {
        let edge = Int(size * displayScale)
        if let cached = MemoPhotoImages.cached(photoID, edge: edge) {
            image = cached
            return
        }
        image = MemoPhotoImages.thumbnail(photoID, load: loadThumbnail)
        guard let data = loadPhoto(photoID) else { return }
        let larger = await Task.detached(priority: .userInitiated) {
            MemoPhotoImages.downsample(data, edge: edge)
        }.value
        if let larger {
            MemoPhotoImages.store(larger, for: photoID, edge: edge)
            image = larger
        }
    }
}
