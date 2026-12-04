import Bedrock
import SwiftUI

struct MonthDaySummaryView: View {
    @Environment(\.theme) private var theme
    let summary: MonthDaySummary
    let onOpen: (MonthSummaryTarget) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(summary.title)
                .headerStyle(.section)
                .foregroundStyle(theme.primaryText)
                .accessibilityLabel(summary.accessibilityTitle)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("month-summary-title")

            if summary.isEmpty {
                Text("Nothing on this day")
                    .font(.body)
                    .foregroundStyle(theme.secondaryText)
                    .accessibilityIdentifier("month-summary-empty")
            }
            ForEach(summary.sections) { section in
                VStack(alignment: .leading, spacing: 6) {
                    Text(section.kind.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.secondaryText)
                        .accessibilityAddTraits(.isHeader)
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(section.rows) { row in
                            MonthSummaryRowView(row: row)
                                .opening(row, with: onOpen)
                        }
                    }
                    .background(theme.listRow, in: .rect(cornerRadius: Radius.xl))
                    .cardHairline(.rect(cornerRadius: Radius.xl))
                }
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("month-summary-section-\(section.kind.rawValue)")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
