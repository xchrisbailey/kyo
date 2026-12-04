import SwiftUI

/// The photos a memo is being given before it exists (the compose sheet and the recorder): their
/// thumbnails, each removable, and the photo menu while there's room.
struct MemoPendingPhotos: View {
    @Environment(\.theme) private var theme
    let photos: [StoredPhoto]
    let onAdd: (StoredPhoto) -> Void
    let onRemove: (UUID) -> Void

    private func load(_ id: UUID) -> Data? {
        photos.first { $0.id == id }?.thumbnail
    }

    private var addPhotoLabel: some View {
        Label {
            // At the largest text sizes the label wraps between words instead of truncating.
            Text("Add photo")
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "photo.badge.plus")
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in
                RemovableMemoPhoto(
                    photoID: photo.id,
                    position: index + 1,
                    size: 64,
                    load: load,
                    onRemove: { onRemove(photo.id) }
                )
            }
            if photos.count < Memo.maximumPhotos {
                MemoPhotoMenu(remaining: Memo.maximumPhotos - photos.count, onAdd: onAdd) {
                    if photos.isEmpty {
                        addPhotoLabel
                    } else {
                        addPhotoLabel.labelStyle(.iconOnly)
                    }
                }
                .font(.subheadline.weight(.semibold))
                .buttonStyle(.bordered)
                .controlSize(.large)
                // A theme with no control tint would leave iOS's blue, and the screen's text color
                // would replace the bordered label's tint.
                .tint(theme.accent)
                .foregroundStyle(theme.accent)
                .accessibilityLabel("Add photo")
                .accessibilityHint("Take a photo or choose from your library")
            }
            Spacer(minLength: 0)
        }
    }
}
