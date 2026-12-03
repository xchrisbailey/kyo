import SwiftUI

/// The shown month and year, at full size.
struct MonthTitle: View {
    @Environment(\.theme) private var theme
    let text: String

    var body: some View {
        Text(text)
            .headerStyle(.largeTitle)
            .foregroundStyle(theme.primaryText)
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("month-header")
    }
}
