import SwiftUI

/// Each kind's mark color beside its name, in slot order.
struct MonthLegendItems: View {
    @Environment(\.theme) private var theme

    var body: some View {
        ForEach(MonthKind.allCases, id: \.self) { kind in
            HStack(spacing: 5) {
                Circle().fill(kind.markColor(in: theme)).frame(width: 7, height: 7)
                Text(kind.title).lineLimit(1)
            }
            .fixedSize()
        }
    }
}
