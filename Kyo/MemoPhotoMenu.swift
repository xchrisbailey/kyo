import AVFoundation
import PhotosUI
import SwiftUI
import UIKit

/// The photo menu: **Take Photo** and **Choose from Library**. The library uses the system
/// picker, which needs no permission. The camera prompts on first use; when camera access is
/// off the menu says so and offers **Open Settings**, and the library keeps working. Each photo
/// chosen is encoded off the main thread and handed to `onAdd`.
struct MemoPhotoMenu<Label: View>: View {
    /// How many more photos the memo can take. At zero the menu is disabled.
    let remaining: Int
    let onAdd: (StoredPhoto) -> Void
    @ViewBuilder let label: () -> Label

    @Environment(\.scenePhase) private var scenePhase
    @State private var cameraAccess = AVCaptureDevice.authorizationStatus(for: .video)
    @State private var isShowingCamera = false
    @State private var isShowingLibrary = false
    @State private var libraryItems: [PhotosPickerItem] = []

    private var isCameraAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    private var isCameraOff: Bool {
        cameraAccess == .denied || cameraAccess == .restricted
    }

    var body: some View {
        Menu {
            if isCameraAvailable {
                if isCameraOff {
                    Button("Camera access is off", systemImage: "camera.badge.ellipsis") {}
                        .disabled(true)
                    Button("Open Settings", systemImage: "gearshape", action: openSettings)
                } else {
                    Button("Take Photo", systemImage: "camera") {
                        Task { await takePhoto() }
                    }
                }
            }
            Button("Choose from Library", systemImage: "photo.on.rectangle") {
                isShowingLibrary = true
            }
        } label: {
            label()
        }
        .disabled(remaining <= 0)
        .photosPicker(
            isPresented: $isShowingLibrary,
            selection: $libraryItems,
            maxSelectionCount: max(1, remaining),
            matching: .images
        )
        .onChange(of: libraryItems) { _, items in
            guard !items.isEmpty else { return }
            libraryItems = []
            Task { await addFromLibrary(items) }
        }
        .fullScreenCover(isPresented: $isShowingCamera) {
            CameraPicker(
                onCapture: { data in
                    isShowingCamera = false
                    Task { await add(data) }
                },
                onCancel: { isShowingCamera = false }
            )
            .ignoresSafeArea()
        }
        .onChange(of: scenePhase) { _, phase in
            // Back from Settings: the answer may have changed.
            if phase == .active { cameraAccess = AVCaptureDevice.authorizationStatus(for: .video) }
        }
    }

    private func takePhoto() async {
        if cameraAccess == .notDetermined {
            // The system prompt, on first use.
            _ = await AVCaptureDevice.requestAccess(for: .video)
            cameraAccess = AVCaptureDevice.authorizationStatus(for: .video)
        }
        if cameraAccess == .authorized {
            isShowingCamera = true
        }
    }

    private func addFromLibrary(_ items: [PhotosPickerItem]) async {
        for item in items {
            guard let data = try? await item.loadTransferable(type: Data.self) else { continue }
            await add(data)
        }
    }

    /// Encodes off the main thread, then attaches.
    private func add(_ source: Data) async {
        let photo = await Task.detached(priority: .userInitiated) { MemoPhotoEncoder.encode(source) }.value
        if let photo { onAdd(photo) }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
