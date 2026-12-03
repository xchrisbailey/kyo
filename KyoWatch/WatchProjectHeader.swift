import SwiftUI

struct WatchProjectHeader: View {
    let project: Project
    let tasks: [DailyTask]
    @ObservedObject var sections: CollapsedSections
    @Environment(\.watchPalette) private var palette

    private var isCollapsed: Bool { sections.isProjectCollapsed(project.id) }
    private var done: Int { tasks.filter(\.isComplete).count }

    var body: some View {
        Button {
            withAnimation { sections.toggleProject(project.id) }
        } label: {
            HStack(alignment: .top, spacing: 5) {
                Text(project.name)
                    .font(.footnote.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.down")
                    .font(.system(size: 8, weight: .semibold))
                    .rotationEffect(.degrees(isCollapsed ? -90 : 0))
                    .padding(.top, 4)
                Spacer(minLength: 2)
                Text("\(done)/\(tasks.count)")
                    .font(.caption2.monospacedDigit())
            }
            .foregroundStyle(palette.secondaryText.style)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(project.name), \(done) of \(tasks.count) done")
        .accessibilityValue(isCollapsed ? "collapsed" : "expanded")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("project-group-collapse-\(project.id.uuidString)")
    }
}
