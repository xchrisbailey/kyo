import Foundation

/// The sheets Today presents, one at a time.
enum TodayPreviewSheet: Identifiable {
    case settings
    case habitForm
    case editHabit(UUID)
    case composeMemo
    case memo(UUID)
    case allMemos
    case allHabits
    case allProjects
    case newProject
    case project(UUID)
    case addProjectTask(UUID)
    case later
    case scheduleTask(UUID)
    case scheduleTaskDraft

    var id: String {
        switch self {
        case .settings: "settings"
        case .habitForm: "habitForm"
        case .editHabit(let id): "editHabit:\(id.uuidString)"
        case .composeMemo: "composeMemo"
        case .memo(let id): "memo:\(id.uuidString)"
        case .allMemos: "allMemos"
        case .allHabits: "allHabits"
        case .allProjects: "allProjects"
        case .newProject: "newProject"
        case .project(let id): "project:\(id.uuidString)"
        case .addProjectTask(let id): "addProjectTask:\(id.uuidString)"
        case .later: "later"
        case .scheduleTaskDraft: "scheduleTaskDraft"
        case .scheduleTask(let id): "scheduleTask:\(id.uuidString)"
        }
    }
}
