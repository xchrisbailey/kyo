import SwiftUI

/// A section's header. Tapping it collapses or expands the section. While collapsed it shows the
/// section's count, if there is one, at the right.
struct WatchSectionHeader: View {
    let title: String
    let section: TodaySectionID
    let sections: CollapsedSections
    /// What the section holds, such as "2/5". Only shown while the section is collapsed.
    let count: WatchCollapsedCount?
    @Environment(\.watchPalette) private var palette
    @ScaledMetric(relativeTo: .headline) private var chevronSize: CGFloat = 8

    private var isCollapsed: Bool { sections.isCollapsed(section) }
    private var shownCount: WatchCollapsedCount? { isCollapsed ? count : nil }

    var body: some View {
        Button {
            withAnimation { sections.toggle(section) }
        } label: {
            HStack(spacing: 5) {
                Text(title)
                    .font(.headline.weight(.semibold))
                Image(systemName: "chevron.down")
                    .font(.system(size: chevronSize, weight: .semibold))
                    .foregroundStyle(palette.secondaryText.style)
                    .rotationEffect(.degrees(isCollapsed ? -90 : 0))
                Spacer(minLength: 4)
                if let shownCount {
                    Text(shownCount.text)
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(palette.secondaryText.style)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(shownCount.map { "\(title), \($0.spoken)" } ?? title)
        .accessibilityValue(isCollapsed ? "collapsed" : "expanded")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("section-header-\(section.rawValue)")
    }
}
