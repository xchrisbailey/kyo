import SwiftUI

struct ProjectMemosSection: View {
    let projectID: UUID
    @ObservedObject var projects: ProjectListStore
    @ObservedObject var store: MemoStore
    let onOpen: (UUID) -> Void
    let onWrite: () -> Void
    let onRecord: () -> Void

    var body: some View {
        ThemedListGroup("Memos") {
            ForEach(projects.memos(in: projectID)) { memo in
                Button { onOpen(memo.id) } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(memo.title)
                        if let detail = memo.detail { Text(detail).font(.caption).lineLimit(2) }
                    }
                }
                .accessibilityIdentifier("project-memo-open-\(memo.id.uuidString)")
            }
            if projects.activeProjects.contains(where: { $0.id == projectID }) {
                Menu {
                    Button("Written memo", action: onWrite)
                        .accessibilityIdentifier("project-add-written-memo")
                    Button("Voice memo", action: onRecord)
                        .accessibilityIdentifier("project-add-voice-memo")
                } label: {
                    Text("Add memo")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("project-add-memo")
            }
        }
    }
}
