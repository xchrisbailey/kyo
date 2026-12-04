import SwiftUI

struct WatchCheckRow: View {
    let title: String
    var detail: String? = nil
    let completed: Bool
    var task = false
    var onToggle: (() -> Void)? = nil
    var onEdit: (() -> Void)? = nil
    var onDelete: (() -> Void)? = nil
    @Environment(\.watchPalette) private var palette
    @ScaledMetric(relativeTo: .footnote) private var checkSize: CGFloat = 17

    var body: some View {
        if let onToggle {
            Button(action: onToggle) {
                rowContent
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(title)
            .accessibilityValue(completed ? "Completed" : "Not completed")
            .accessibilityHint(completed ? "Reopens this task" : "Marks this task complete")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction(named: "Edit") { onEdit?() }
            .accessibilityAction(named: "Delete") { onDelete?() }
        } else {
            rowContent
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(title)
                .accessibilityValue(completed ? "Completed" : "Not completed")
                .accessibilityHint(detail ?? "")
        }
    }

    private var rowContent: some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                .font(.system(size: checkSize, weight: .regular))
                .foregroundStyle(completed ? palette.accent.color : palette.secondaryText.color)
                .padding(.top, 1)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.footnote, weight: .regular))
                    .strikethrough(completed && task, color: palette.secondaryText.color)
                    .foregroundStyle(completed ? palette.secondaryText.color : palette.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail {
                    Text(detail)
                        .font(.caption2)
                        .foregroundStyle(palette.secondaryText.style)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 7)
    }
}
