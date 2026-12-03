import Foundation

/// The sheet Today shows over its list: adding a task or editing one.
enum WatchPreviewSheet: Identifiable {
    case add
    case edit(DailyTask)

    var id: String {
        switch self {
        case .add: "add"
        case .edit(let task): "edit-\(task.id.uuidString)"
        }
    }
}
