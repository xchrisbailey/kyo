import Foundation

/// The memo a sheet shows, by id, so `.sheet(item:)` can present it.
struct OpenMemo: Identifiable {
    let id: UUID
}
