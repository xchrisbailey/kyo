import SwiftUI

extension View {
    /// Keeps bars horizontal where iOS would otherwise stand them up at the side.
    @ViewBuilder
    func horizontalBars() -> some View {
        if #available(iOS 27.1, *) {
            toolbarVerticalBehavior(.disabled)
        } else {
            self
        }
    }
}
