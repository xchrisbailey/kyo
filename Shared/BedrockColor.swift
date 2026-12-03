import SwiftUI
import UIKit

extension UIColor {
    /// A Bedrock color as UIKit holds it. The phone's Bedrock theme and the Watch's Bedrock palette
    /// both come through here, so a token is rounded the same way on both sides: Bedrock's colors
    /// are stored at Float precision, which is not quite the Double a hex value would give.
    convenience init(bedrock color: Color) {
        self.init(color)
    }
}

extension WatchPaletteColor {
    /// A Bedrock color as a fixed Watch value. Pass a ramp member: a semantic color resolves to its
    /// light value on a phone, where this code also runs.
    static func bedrock(_ color: Color) -> WatchPaletteColor {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, opacity: CGFloat = 0
        guard UIColor(bedrock: color).getRed(&red, green: &green, blue: &blue, alpha: &opacity) else {
            preconditionFailure("A Bedrock color has no RGB components for the Watch palette")
        }
        return .fixed(red: red, green: green, blue: blue, opacity: opacity)
    }
}
