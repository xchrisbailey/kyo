import SwiftUI

/// A Written memo's text, editable. Its first line is the title.
struct MemoCardEditor: View {
    @Environment(\.theme) private var theme
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        TextField("Write something. The first line is the title.", text: $text, axis: .vertical)
            .font(.body)
            .lineLimit(6...)
            .focused(isFocused)
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 160, alignment: .topLeading)
            .background(theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityLabel("Memo text")
            .accessibilityIdentifier("memo-text")
    }
}
