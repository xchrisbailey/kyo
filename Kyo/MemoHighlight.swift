import SwiftUI

/// Marks the matched words of a search in a memo's text.
enum MemoHighlight {
    static func attributed(_ text: String, matching query: String, theme: Theme) -> AttributedString {
        attributed(text, ranges: MemoSearch.ranges(of: query, in: text), theme: theme)
    }

    static func attributed(_ snippet: MemoSnippet, theme: Theme) -> AttributedString {
        attributed(snippet.text, ranges: snippet.highlights, theme: theme)
    }

    private static func attributed(_ text: String, ranges: [Range<String.Index>], theme: Theme) -> AttributedString {
        var result = AttributedString(text)
        for range in ranges {
            guard let marked = Range(range, in: result) else { continue }
            result[marked].inlinePresentationIntent = .stronglyEmphasized
            result[marked].foregroundColor = theme.primaryText
            result[marked].backgroundColor = theme.accent.opacity(0.22)
        }
        return result
    }
}
