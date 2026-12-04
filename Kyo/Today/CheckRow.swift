import SwiftUI

private struct CheckRow: View {
    @Environment(\.theme) private var theme
    @ScaledMetric(relativeTo: .body) private var checkboxSide: CGFloat = 23
    @ScaledMetric(relativeTo: .body) private var checkmarkSize: CGFloat = 11
    @ScaledMetric(relativeTo: .body) private var targetSide: CGFloat = 44
    let title: String
    var trailing: String? = nil
    let isComplete: Bool
    var isTask = false
    var onToggle: (() -> Void)? = nil

    @ViewBuilder
    var body: some View {
        if onToggle == nil {
            row
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(title)
                .accessibilityValue(isComplete ? "Completed" : "Not completed")
                .accessibilityHint(trailing ?? "")
        } else {
            row
                .accessibilityElement(children: .contain)
        }
    }

    private var row: some View {
        HStack(spacing: 10) {
            checkbox

            Text(title)
                .font(.body)
                .foregroundStyle(isComplete ? theme.secondaryText : theme.primaryText)
                .strikethrough(isComplete && isTask, color: theme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let trailing {
                Text(trailing)
                    .font(.caption)
                    .foregroundStyle(theme.secondaryText)
                    .fixedSize()
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .frame(minHeight: 55)
    }

    @ViewBuilder
    private var checkbox: some View {
        if let onToggle {
            Button(action: onToggle) {
                checkboxGlyph
                    .frame(width: max(44, targetSide), height: max(44, targetSide))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(title)
            .accessibilityValue(isComplete ? "Completed" : "Not completed")
            .accessibilityHint(isComplete ? "Reopens this task" : "Marks this task complete")
        } else {
            checkboxGlyph
                .accessibilityHidden(true)
        }
    }

    private var checkboxGlyph: some View {
        ZStack {
            Circle()
                .strokeBorder(isComplete ? theme.accent : theme.tertiaryText, lineWidth: 1.5)
                .background(Circle().fill(isComplete ? theme.accent : .clear))
                .frame(width: checkboxSide, height: checkboxSide)
            if isComplete {
                Image(systemName: "checkmark")
                    .font(.system(size: checkmarkSize, weight: .bold))
                    .foregroundStyle(theme.onAccent)
            }
        }
    }
}
