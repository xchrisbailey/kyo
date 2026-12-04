import SwiftUI

/// An event's title with its location on a second line. The location is shown only once measured to fit
/// on one line, and never at accessibility sizes; until it's measured it stays out, so a long one can't
/// widen the row. The Schedule's rows and Month's Day summary rows both draw it.
struct EventTitleAndLocation: View {
    @Environment(\.theme) private var theme
    let title: String
    /// The trimmed location, when there is one.
    let location: String?
    /// Whether the event has ended, which dims the text.
    let isPast: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// The width the title and location column is given, and the width the location needs on one line.
    @State private var textWidth: CGFloat = 0
    @State private var locationWidth: CGFloat = .infinity

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.body)
                .foregroundStyle(isPast ? theme.secondaryText : theme.primaryText)
                .lineLimit(2)
            if showsLocation, let location {
                Text(location)
                    .font(.footnote)
                    .foregroundStyle(isPast ? theme.tertiaryText : theme.secondaryText)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { textWidth = $0 }
        .background { locationMeasure }
    }

    /// An invisible copy of the location at its natural one-line width.
    @ViewBuilder
    private var locationMeasure: some View {
        if let location {
            Text(location)
                .font(.footnote)
                .lineLimit(1)
                .fixedSize()
                .hidden()
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { locationWidth = $0 }
        }
    }

    private var showsLocation: Bool {
        location != nil && !dynamicTypeSize.isAccessibilitySize && locationWidth <= textWidth
    }
}
