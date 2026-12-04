import SwiftUI

/// Collects a task's text using native text input (the watchOS `TextField` offers dictation,
/// Scribble, and the on-screen keyboard), for both adding a task and editing one. Submitting or
/// tapping the button with blank text changes nothing (the store ignores it); dismissing without
/// submitting also changes nothing, matching the phone's abandoned-draft behavior.
struct WatchTaskTextSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: String
    let title: String
    let placeholder: String
    let buttonLabel: String
    let buttonHint: String
    let save: (String) -> Void
    @Environment(\.watchPalette) private var palette

    init(
        title: String,
        placeholder: String,
        initialText: String,
        buttonLabel: String,
        buttonHint: String,
        save: @escaping (String) -> Void
    ) {
        self.title = title
        self.placeholder = placeholder
        self.buttonLabel = buttonLabel
        self.buttonHint = buttonHint
        self.save = save
        _draft = State(initialValue: initialText)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(title).font(.headline)

                TextField(placeholder, text: $draft)
                    .font(.footnote)
                    .submitLabel(.done)
                    .onSubmit(commit)
                    .accessibilityLabel(placeholder)
                    .accessibilityIdentifier("task-text-editor")

                Button(buttonLabel) { commit() }
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 42)
                    // A bordered button's label is the tint, which the root text style would override.
                    .foregroundStyle(.tint)
                    .tint(palette.accent.color)
                    .accessibilityHint(buttonHint)
                    .accessibilityIdentifier("task-text-save")
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 12)
        }
        .scrollIndicators(.hidden)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }

    private func commit() {
        save(draft)
        dismiss()
    }
}
