import Foundation

/// Labels, icons and formatting shared by the memo views.
enum MemoPresentation {
    /// "Written memo", "Voice memo", or "Photo memo" for a photo-only memo.
    static func kindName(for memo: Memo) -> String {
        if memo.isPhotoOnly { return Memo.photoOnlyTitle }
        return switch memo.kind {
        case .written: "Written memo"
        case .voice: "Voice memo"
        }
    }

    static func icon(for memo: Memo) -> String {
        if memo.isPhotoOnly { return "photo" }
        return switch memo.kind {
        case .written: "text.alignleft"
        case .voice: "waveform"
        }
    }

    static func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }
}
