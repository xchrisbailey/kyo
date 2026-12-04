import SwiftUI

/// The Add menu, a clear Liquid Glass button with an accent icon, floating over the content on Today and Month.
struct AddItemButton: View {
    @Environment(\.theme) private var theme
    let addTask: () -> Void
    let addHabit: () -> Void
    let addWrittenMemo: () -> Void
    let addVoiceMemo: () -> Void
    @ScaledMetric(relativeTo: .title2) private var glyphSize: CGFloat = 24
    @ScaledMetric(relativeTo: .title2) private var side: CGFloat = 56

    var body: some View {
        Menu {
            Button("Task", systemImage: "checkmark.circle", action: addTask)
                .accessibilityIdentifier("add-item-task")
            Button("Habit", systemImage: "repeat", action: addHabit)
                .accessibilityIdentifier("add-item-habit")
            Button("Written memo", systemImage: "text.alignleft", action: addWrittenMemo)
                .accessibilityIdentifier("add-item-written-memo")
            Button("Voice memo", systemImage: "waveform", action: addVoiceMemo)
                .accessibilityIdentifier("add-item-voice-memo")
        } label: {
            Image(systemName: "plus")
                .font(.system(size: min(glyphSize, 30), weight: .semibold))
                .foregroundStyle(theme.accent)
                // Capped: the button floats over Today's content, so at accessibility sizes it would cover it.
                .frame(width: min(max(56, side), 72), height: min(max(56, side), 72))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: Circle())
        .accessibilityLabel("Add an item")
        .accessibilityHint("Adds a task, a habit or a memo")
        .accessibilityIdentifier("add-item")
    }
}
