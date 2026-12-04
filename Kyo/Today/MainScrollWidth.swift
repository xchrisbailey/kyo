import Bedrock
import CoreGraphics

/// How wide the main scroll view is, in the bands its layout changes at. MainScroll stores this
/// rather than the raw width, so only crossing a band re-evaluates the tab's content.
enum MainScrollWidth: Equatable {
    /// Under 360 points, such as iPhone Duo's outer display.
    case compact
    /// 360 to 680 points: an iPhone.
    case regular
    /// Over 680 points, short of room for two columns.
    case wide
    /// 900 points or more: room for two readable columns on Today.
    case twoColumn

    init(_ width: CGFloat) {
        switch width {
        case ..<360: self = .compact
        case ...680: self = .regular
        case ..<900: self = .wide
        default: self = .twoColumn
        }
    }

    var horizontalPadding: CGFloat {
        switch self {
        case .compact: Space.s4
        case .regular: Space.s5
        case .wide, .twoColumn: Space.s6
        }
    }
}
