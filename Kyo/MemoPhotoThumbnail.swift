import SwiftUI
import UIKit

/// A square thumbnail of a photo from its small stored copy.
struct MemoPhotoThumbnail: View {
    @Environment(\.theme) private var theme
    let photoID: UUID
    let size: CGFloat
    let load: (UUID) -> Data?

    var body: some View {
        Group {
            if let image = MemoPhotoImages.thumbnail(photoID, load: load) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                theme.secondaryText.opacity(0.15)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
