import SwiftUI

/// The up-to-4 thumbnails under a row's detail line.
struct MemoRowThumbnails: View {
    let photoIDs: [UUID]
    let load: (UUID) -> Data?

    var body: some View {
        HStack(spacing: 6) {
            ForEach(photoIDs.prefix(Memo.maximumPhotos), id: \.self) { id in
                MemoPhotoThumbnail(photoID: id, size: 40, load: load)
            }
        }
        .accessibilityHidden(true)
    }
}
