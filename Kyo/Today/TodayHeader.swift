import SwiftUI

/// The top bar, the Today title and the date.
struct TodayHeader: View {
    @Environment(\.theme) private var theme
    let currentDate: Date
    let openSettings: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TopBar(openSettings: openSettings)
                .padding(.bottom, 17)

            Text("Today")
                .headerStyle(.largeTitle)
                .foregroundStyle(theme.primaryText)

            Text(currentDate, format: .dateTime.weekday(.wide).month(.wide).day())
                .font(.body)
                .foregroundStyle(theme.secondaryText)
                .padding(.top, 5)
                .accessibilityLabel(currentDate.formatted(.dateTime.weekday(.wide).month(.wide).day().year()))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 18)
    }
}
