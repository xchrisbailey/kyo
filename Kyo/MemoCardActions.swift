import SwiftUI

/// Always one row up to the default text size, where a long label wraps between words. Above it
/// the row would break words apart, so it's kept only while every label fits on one line, and
/// the buttons stack when they don't.
struct MemoCardActions: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let canShare: Bool
    let isReadOnly: Bool
    let onShare: () -> Void
    let onMakeTasks: () -> Void
    let onDelete: () -> Void

    var body: some View {
        if dynamicTypeSize <= .large {
            HStack(spacing: 10) { buttons }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { buttons }
                VStack(alignment: .leading, spacing: 10) { buttons }
            }
        }
    }

    private var buttons: MemoCardActionButtons {
        MemoCardActionButtons(canShare: canShare, isReadOnly: isReadOnly, onShare: onShare, onMakeTasks: onMakeTasks, onDelete: onDelete)
    }
}
