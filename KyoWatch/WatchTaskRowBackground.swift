import SwiftUI

/// One task row's slice of the rounded section background, so consecutive rows join into the
/// same rounded shape.
struct WatchTaskRowBackground: View {
    enum Position {
        case only, first, middle, last

        static func position(index: Int, count: Int) -> Position {
            switch (index == 0, index == count - 1) {
            case (true, true): .only
            case (true, false): .first
            case (false, true): .last
            case (false, false): .middle
            }
        }
    }

    let position: Position
    @Environment(\.watchPalette) private var palette

    var body: some View {
        let radius: CGFloat = 13
        let top = (position == .only || position == .first) ? radius : 0
        let bottom = (position == .only || position == .last) ? radius : 0
        UnevenRoundedRectangle(
            topLeadingRadius: top,
            bottomLeadingRadius: bottom,
            bottomTrailingRadius: bottom,
            topTrailingRadius: top,
            style: .continuous
        )
        .fill(palette.listRow.style)
        .padding(.horizontal, 10)
        .padding(.vertical, -2.5)  // covers the ~5 pt gap watchOS leaves between list rows
    }
}
