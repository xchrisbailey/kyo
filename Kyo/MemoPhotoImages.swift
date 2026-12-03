import ImageIO
import UIKit

/// Decoded photo images for the memo views, kept so scrolling a row or reopening a card doesn't
/// decode them again. Thumbnails come from the small stored JPEG; the card's larger images are
/// the stored HEIC downsampled with ImageIO, never decoded at full size.
@MainActor
enum MemoPhotoImages {
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 64
        return cache
    }()

    static func cached(_ id: UUID, edge: Int) -> UIImage? {
        cache.object(forKey: key(id, edge))
    }

    static func store(_ image: UIImage, for id: UUID, edge: Int) {
        cache.setObject(image, forKey: key(id, edge))
    }

    /// The small stored thumbnail as an image.
    static func thumbnail(_ id: UUID, load: (UUID) -> Data?) -> UIImage? {
        if let image = cached(id, edge: 0) { return image }
        guard let data = load(id), let image = UIImage(data: data) else { return nil }
        store(image, for: id, edge: 0)
        return image
    }

    /// `data` scaled so its longest edge is `edge` pixels. Safe off the main thread.
    nonisolated static func downsample(_ data: Data, edge: Int) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = MemoPhotoEncoder.downsampled(source, maximumEdge: edge)
        else { return nil }
        return UIImage(cgImage: image)
    }

    private static func key(_ id: UUID, _ edge: Int) -> NSString {
        "\(id.uuidString)-\(edge)" as NSString
    }
}
