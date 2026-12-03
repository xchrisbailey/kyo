import SwiftUI

/// The note on a Voice memo that reached the recording cap.
struct MemoCapNote: View {
    @Environment(\.theme) private var theme
    let note: String

    var body: some View {
        Label(note, systemImage: "clock.badge.exclamationmark")
            .font(.footnote.weight(.medium))
            .foregroundStyle(theme.warningText)
    }
}
