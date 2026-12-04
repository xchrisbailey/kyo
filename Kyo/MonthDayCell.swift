import SwiftUI

struct MonthDayCell: View {
    @Environment(\.theme) private var theme
    let day: MonthDay
    let select: () -> Void
    @ScaledMetric(relativeTo: .body) private var cellHeight = 52.0

    var body: some View {
        Button(action: select) {
            VStack(spacing: 4) {
                Text("\(day.number)")
                    .font(.body)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(day.isToday ? theme.todayNumeral : theme.primaryText)
                    .frame(minWidth: 30, minHeight: 30)
                    .background {
                        if day.isToday { Circle().fill(theme.accent) }
                    }
                HStack(spacing: 3) {
                    ForEach(Array(zip(MonthKind.allCases, day.marks)), id: \.0) { kind, mark in
                        MarkSlot(kind: kind, mark: mark)
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: cellHeight)
            .background {
                if day.isSelected {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(theme.accent.opacity(0.14))
                        .overlay {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(theme.accent, lineWidth: 1.5)
                        }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.accessibilityLabel)
        .accessibilityAddTraits(day.isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("month-day-\(day.identifier)")
    }
}
