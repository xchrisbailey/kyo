import SwiftUI

struct ProjectMemoDetail: View {
    let id: UUID
    let projectID: UUID
    @ObservedObject var store: MemoStore
    @ObservedObject var projects: ProjectListStore
    let languageModel: any OnDeviceLanguageModel

    var body: some View {
        if let memo = store.memo(id: id) {
            MemoCardSheet(memo: memo, store: store, languageModel: languageModel,
                taskList: projects.taskList, projects: projects.projects,
                isReadOnly: projects.archivedProjects.contains { $0.id == projectID })
        }
    }
}
