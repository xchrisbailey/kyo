import SwiftUI

/// The open memo: kind · time (· duration), the title, an action row with Share, Memo → Task and Delete,
/// the photo carousel with its add slot, and the text editor. Edits save immediately. Closing a
/// Written memo emptied of text discards it unless it has photos.
///
/// A Voice memo adds the cap note, its Transcript area (Transcribing…, or **Try again** with No
/// transcript, or the editable Transcript) and the audio player pinned to the bottom. Deleting
/// one confirms first.
struct MemoCardSheet: View {
    @Environment(\.projectsEnabled) private var projectsEnabled
    let memo: Memo
    var projects: [Project] = []
    var onAssign: ((UUID?) -> Void)?
    var isReadOnly: Bool = false
    let onEdit: (String) -> Void
    /// Names a Voice memo. The user's title replaces a generated one for good.
    let onRename: (String) -> Void
    let onDelete: () -> Void
    let onClose: () -> Void
    let loadAudio: () -> Data?
    let loadThumbnail: (UUID) -> Data?
    let loadPhoto: (UUID) -> Data?
    let onAddPhoto: (StoredPhoto) -> Void
    let onRemovePhoto: (UUID) -> Void
    let onRetryTranscription: () -> Void
    /// Starts **Memo → Task** for the memo's text, empty when it has none.
    let makeTaskSuggestions: (String) -> MemoTaskSuggestions

    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    /// A Voice memo's title as shown in its field.
    @State private var title: String
    @State private var isConfirmingDelete = false
    @State private var taskSuggestions: MemoTaskSuggestions?
    @State private var shareItems: ShareItems?
    @FocusState private var isEditorFocused: Bool
    @FocusState private var isTitleFocused: Bool

    init(
        memo: Memo,
        onEdit: @escaping (String) -> Void,
        onRename: @escaping (String) -> Void,
        onDelete: @escaping () -> Void,
        onClose: @escaping () -> Void,
        loadAudio: @escaping () -> Data?,
        loadThumbnail: @escaping (UUID) -> Data?,
        loadPhoto: @escaping (UUID) -> Data?,
        onAddPhoto: @escaping (StoredPhoto) -> Void,
        onRemovePhoto: @escaping (UUID) -> Void,
        onRetryTranscription: @escaping () -> Void,
        makeTaskSuggestions: @escaping (String) -> MemoTaskSuggestions,
        projects: [Project] = [],
        onAssign: ((UUID?) -> Void)? = nil,
        isReadOnly: Bool = false
    ) {
        self.memo = memo
        self.projects = projects
        self.onAssign = onAssign
        self.isReadOnly = isReadOnly
        self.onEdit = onEdit
        self.onRename = onRename
        self.onDelete = onDelete
        self.onClose = onClose
        self.loadAudio = loadAudio
        self.loadThumbnail = loadThumbnail
        self.loadPhoto = loadPhoto
        self.onAddPhoto = onAddPhoto
        self.onRemovePhoto = onRemovePhoto
        self.onRetryTranscription = onRetryTranscription
        self.makeTaskSuggestions = makeTaskSuggestions
        _text = State(initialValue: memo.text)
        _title = State(initialValue: memo.title)
    }

    /// The card for any memo, from Today or memo history, wired to the store. **Memo → Task**
    /// adds to **Today**, whatever the memo's day.
    init(memo: Memo, store: MemoStore, languageModel: any OnDeviceLanguageModel, taskList: TaskListStore, projects: [Project] = [], isReadOnly: Bool = false) {
        let id = memo.id
        self.init(
            memo: memo,
            onEdit: { text in store.editMemo(id: id, text: text) },
            onRename: { title in store.renameMemo(id: id, title: title) },
            onDelete: { store.deleteMemo(id: id) },
            onClose: { store.closeMemo(id: id) },
            loadAudio: { store.audioData(forMemoID: id) },
            loadThumbnail: { store.thumbnailData(forPhotoID: $0) },
            loadPhoto: { store.photoData(forPhotoID: $0) },
            onAddPhoto: { photo in store.addPhoto(photo, toMemoID: id) },
            onRemovePhoto: { photoID in store.removePhoto(id: photoID, fromMemoID: id) },
            onRetryTranscription: { store.retryTranscription(id: id) },
            makeTaskSuggestions: { text in
                MemoTaskSuggestions(memoText: text, model: languageModel, tasks: taskList)
            },
            projects: projects,
            onAssign: { store.assignMemo(id: id, to: $0) },
            isReadOnly: isReadOnly
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                MemoCardHeader(
                    memo: memo,
                    isReadOnly: isReadOnly,
                    text: text,
                    title: $title,
                    isTitleFocused: $isTitleFocused,
                    onDismiss: { dismiss() }
                )
                if let note = memo.capNote {
                    MemoCapNote(note: note)
                }
                MemoCardActions(
                    canShare: MemoSharePayload.canShare(memo, currentText: isReadOnly ? memo.text : text),
                    isReadOnly: isReadOnly,
                    onShare: share,
                    onMakeTasks: makeTasks,
                    onDelete: requestDelete
                )
                if projectsEnabled, !isReadOnly, let onAssign, projects.contains(where: { !$0.isArchived }) || memo.projectID != nil {
                    MemoCardProjectMenu(memo: memo, projects: projects, onAssign: onAssign)
                }
                MemoPhotoCarousel(
                    photoIDs: memo.photoIDs,
                    loadThumbnail: loadThumbnail,
                    loadPhoto: loadPhoto,
                    onAdd: onAddPhoto,
                    onRemove: onRemovePhoto,
                    isReadOnly: isReadOnly
                )
                if isReadOnly {
                    Text(memo.text)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("memo-reference-text")
                } else if memo.kind == .voice {
                    MemoTranscriptArea(
                        state: memo.transcriptState ?? .noTranscript,
                        text: $text,
                        isFocused: $isEditorFocused,
                        onRetry: onRetryTranscription
                    )
                } else {
                    MemoCardEditor(text: $text, isFocused: $isEditorFocused)
                }
            }
            .padding(20)
        }
        .themedText()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if memo.kind == .voice {
                MemoAudioPlayerBar(loadAudio: loadAudio, duration: memo.duration)
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onChange(of: text) { _, newText in if !isReadOnly { onEdit(newText) } }
        // Typing a title is renaming; a generated title arriving in the field is not.
        .onChange(of: title) { _, newTitle in
            if isTitleFocused && !isReadOnly { onRename(newTitle) }
        }
        // A generated title that arrives while the card is open shows, unless the user is typing.
        .onChange(of: memo.title) { _, newTitle in
            if !isTitleFocused { title = newTitle }
        }
        .onChange(of: isTitleFocused) { _, isFocused in
            if !isFocused { title = memo.title }
        }
        // A Transcript that arrives while the card is open replaces the empty one shown.
        .onChange(of: memo.transcriptState) { _, _ in
            if memo.kind == .voice { text = memo.text }
        }
        .confirmationDialog("Delete this voice memo?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                onDelete()
                dismiss()
            }
        } message: {
            Text("Its audio and transcript are removed. This can't be undone.")
        }
        .sheet(item: $taskSuggestions) { suggestions in
            MemoTaskSheet(suggestions: suggestions)
        }
        .sheet(item: $shareItems) { items in
            ShareSheet(items: items) { shareItems = nil }
                .presentationDetents([.medium, .large])
        }
        .onDisappear(perform: onClose)
    }

    private func makeTasks() {
        taskSuggestions = makeTaskSuggestions(memo.taskSourceText(currentText: text))
    }

    /// A Voice memo confirms first; any other memo is deleted at once and the card closes.
    private func requestDelete() {
        if memo.kind == .voice {
            isConfirmingDelete = true
        } else {
            onDelete()
            dismiss()
        }
    }

    /// Reads the photo bytes only now, when the user shares, and opens the share sheet.
    private func share() {
        shareItems = ShareItems(MemoSharePayload.make(for: memo, currentText: isReadOnly ? memo.text : text, loadPhoto: loadPhoto))
    }
}
