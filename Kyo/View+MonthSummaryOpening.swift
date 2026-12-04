import SwiftUI

extension View {
    /// Makes a Day summary row a button that opens its target. A row with no target stays as it is.
    @ViewBuilder
    func opening(_ row: MonthSummaryRow, with open: @escaping (MonthSummaryTarget) -> Void) -> some View {
        if let target = row.target {
            Button { open(target) } label: { contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityAddTraits(.isButton)
        } else {
            self
        }
    }
}
