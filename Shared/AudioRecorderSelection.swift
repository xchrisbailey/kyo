import Foundation

/// Picks the recorder behind a **Voice memo** recording: the device's microphone, or, for screenshot
/// runs and UI tests in a Debug build, a stand-in that needs no microphone. A simulator launched by
/// a test can't be granted the host's microphone without a system prompt, and a recording is only
/// paused when something else takes the audio (a call, Siri), which a UI test can't cause; the
/// stand-in covers both.
enum AudioRecorderSelection {
    /// Set to `recording` for a recording that carries on, or `interrupted` for one that pauses a
    /// moment after it starts, as a call would make it. Read only alongside `KYO_IN_MEMORY_STORE=1`.
    static let fakeEnvironmentKey = "KYO_FAKE_RECORDER"

    @MainActor
    static func make(
        environment: [String: String] = ProcessInfo.processInfo.environment,
        device: () -> any AudioRecording
    ) -> any AudioRecording {
        #if DEBUG
        if KyoModelContainer.isInMemoryRequested(in: environment),
           let name = environment[fakeEnvironmentKey],
           let script = StandInAudioRecorder.Script(rawValue: name) {
            return StandInAudioRecorder(script: script)
        }
        #endif
        return device()
    }
}

#if DEBUG
/// Records nothing: access is granted, the level moves in a fixed pattern so the waveform looks
/// alive and the same in every run, and stopping returns a few seconds of tones.
@MainActor
final class StandInAudioRecorder: AudioRecording {
    enum Script: String {
        case recording
        case interrupted
    }

    private let script: Script
    private var tick = 0

    var interruptionHandler: (@MainActor () -> Void)?
    let microphoneAccess = MicrophoneAccess.granted

    init(script: Script) {
        self.script = script
    }

    var level: Float {
        tick += 1
        let wave = (sin(Double(tick) * 0.7) + sin(Double(tick) * 0.23)) / 4 + 0.5
        return Float(min(max(wave, 0.05), 1))
    }

    func requestMicrophoneAccess() async -> MicrophoneAccess { .granted }

    func start(recordingID: UUID, startedAt: Date) async throws {
        guard script == .interrupted else { return }
        // Long enough for the waveform to fill a little before it pauses.
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(1.5))
            self?.interruptionHandler?()
        }
    }

    func pause() {}
    func resume() async throws {}
    func stop() throws -> Data { SeedAudio.make() }
    func discard() {}
    func recoverPartialRecordings() -> [RecordedAudio] { [] }
    func removeRecordingFile(id: UUID) {}
}
#endif