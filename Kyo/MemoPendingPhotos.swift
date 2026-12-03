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
                    HStack(spacing: 6) {
                        Image(systemName: "photo.badge.plus")
                        if photos.isEmpty { Text("Add photo") }
                    }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.accent)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .background(theme.accent.opacity(0.12), in: Capsule())
                        .contentShape(Capsule())
                }
                .accessibilityLabel("Add photo")
                .accessibilityHint("Take a photo or choose from your library")
            }
            Spacer(minLength: 0)
        }
    }
}
