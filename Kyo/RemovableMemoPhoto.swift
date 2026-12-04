import SwiftUI

/// A thumbnail with a button that removes it.
struct RemovableMemoPhoto: View {
    @Environment(\.theme) private var theme
    let photoID: UUID
    let position: Int
    let size: CGFloat
    let load: (UUID) -> Data?
    let onRemove: () -> Void

    var body: some View {
        MemoPhotoThumbnail(photoID: photoID, size: size, load: load)
            .overlay(alignment: .topTrailing) {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(theme.onScrim, theme.scrim)
                        .frame(width: 44, height: 44, alignment: .topTrailing)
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
