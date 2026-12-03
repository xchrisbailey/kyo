import SwiftUI

/// The compose sheet behind **+ > Written memo**, with a photo menu and up to 4 photos. Save keeps
/// the text and photos as a memo; a memo with neither is discarded. Cancel keeps nothing.
struct WrittenMemoComposeSheet: View {
    @Environment(\.theme) private var theme
    var projects: [Project] = []
    let onSave: (String, [StoredPhoto], UUID?) -> Void
    /// Reports whether the sheet holds unsaved text or photos, so quick capture leaves it alone.
    var onDraftChange: (Bool) -> Void = { _ in }

    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var photos: [StoredPhoto] = []
    @State private var projectID: UUID?
    @FocusState private var isFocused: Bool

    init(
        projects: [Project] = [],
        initialProjectID: UUID? = nil,
        onSave: @escaping (String, [StoredPhoto], UUID?) -> Void,
        onDraftChange: @escaping (Bool) -> Void = { _ in }
    ) {
        self.projects = projects
        self.onSave = onSave
        self.onDraftChange = onDraftChange
        _projectID = State(initialValue: initialProjectID)
    }

    private var hasDraft: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !photos.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    TextField("Write a memo. The first line becomes its title.", text: $text, axis: .vertical)
                        .font(.body)
                        .lineLimit(6...)
                        .focused($isFocused)
                        .padding(14)
                        .frame(maxWidth: .infinity, minHeight: 160, alignment: .topLeading)
                        .background(theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .accessibilityLabel("Memo text")
                        .accessibilityIdentifier("memo-compose-text")
                    MemoProjectPicker(projects: projects, projectID: $projectID)
                    MemoPendingPhotos(
                        photos: photos,
                        onAdd: { photo in
                            if photos.count < Memo.maximumPhotos, !photos.contains(where: { $0.id == photo.id }) {
                                photos.append(photo)
                            }
                        },
                        onRemove: { id in photos.removeAll { $0.id == id } }
                    )
                }
                .padding(20)
            }
            .themedText()
            .themedNavigationTitle("Written memo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .accessibilityIdentifier("memo-compose-cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(text, photos, projectID)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .accessibilityIdentifier("memo-compose-save")
                }
            }
        }
        .presentationDetents([.medium, .large])
        .onAppear { isFocused = true }
        .onChange(of: hasDraft) { _, hasDraft in onDraftChange(hasDraft) }
    }
}
