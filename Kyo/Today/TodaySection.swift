import SwiftUI

struct TodaySection<Content: View>: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let title: String
    let note: String
    /// Shown in place of `note` while the section is collapsed, such as "2 of 5 done".
    var collapsedSummary: String?
    let section: TodaySectionID
    @ObservedObject var sections: CollapsedSections
    /// A link at the right of the header, such as **See all**. It stays when the section is collapsed.
    var linkTitle: String?
    /// What VoiceOver says about where the link leads.
    var linkHint: String?
    var linkAction: () -> Void = {}
    @ViewBuilder let content: Content

    private var isCollapsed: Bool { sections.isCollapsed(section) }
    private var shownNote: String { isCollapsed ? (collapsedSummary ?? note) : note }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) {
                    collapseButton
                    headerLink
                }
                .padding(.vertical, 8)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    collapseButton
                    headerLink
                }
                .frame(minHeight: 51)
            }

            if !isCollapsed {
                content
                    .background(theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .cardHairline(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .accessibilityElement(children: .contain)
            }
        }
    }

    private var sectionTitle: some View {
        HStack(spacing: 7) {
            Text(title)
                .headerStyle(.section)
                .foregroundStyle(theme.primaryText)
            Image(systemName: "chevron.down")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(theme.secondaryText)
                .rotationEffect(.degrees(isCollapsed ? -90 : 0))
        }
    }

    private var collapseButton: some View {
        Button {
            withAnimation { sections.toggle(section) }
        } label: {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 4) {
                        sectionTitle
                        Text(shownNote)
                            .font(.caption)
                            .foregroundStyle(theme.secondaryText)
                    }
                    .frame(maxWidth: .infinity, minHeight: 51, alignment: .leading)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        sectionTitle
                        Spacer(minLength: 8)
                        Text(shownNote)
                            .font(.caption)
                            .foregroundStyle(theme.secondaryText)
                            .multilineTextAlignment(.trailing)
                    }
                    .frame(maxWidth: .infinity, minHeight: 51)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(shownNote)")
        .accessibilityValue(isCollapsed ? "collapsed" : "expanded")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("section-header-\(section.rawValue)")
    }

    @ViewBuilder
    private var headerLink: some View {
        if let linkTitle {
            Button(action: linkAction) {
                Text(linkTitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.accent)
                    .padding(.leading, dynamicTypeSize.isAccessibilitySize ? 0 : 6)
                    .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : nil, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(linkHint ?? "")
            .accessibilityIdentifier("section-link-\(section.rawValue)")
        }
    }
}
