import AVFoundation
import Foundation
import ImageIO
import SwiftData
import UniformTypeIdentifiers

/// Picks the content a launch starts with: none, as normal, or a named fixture for screenshot runs
/// and UI tests. Seeding happens only in a Debug build and only into an in-memory store
/// (`KYO_IN_MEMORY_STORE`), so a release build or a launch on real data never sees it.
enum SeedFixtureSelection {
    /// Set to a `SeedFixture` raw value, such as `today`, alongside `KYO_IN_MEMORY_STORE=1`.
    static let fixtureEnvironmentKey = "KYO_SEED_FIXTURE"

    /// The fixture this launch asked for. Always nil in a release build or an on-disk launch.
    static func fixture(in environment: [String: String] = ProcessInfo.processInfo.environment) -> SeedFixture? {
        #if DEBUG
        guard KyoModelContainer.isInMemoryRequested(in: environment),
              let name = environment[fixtureEnvironmentKey] else { return nil }
        return SeedFixture(rawValue: name)
        #else
        return nil
        #endif
    }

    /// Fills the Watch's throwaway content suite with the requested fixture, as if the phone had
    /// sent it, before any store reads it.
    @MainActor
    static func seedWatchIfRequested(
        into defaults: UserDefaults,
        environment: [String: String] = ProcessInfo.processInfo.environment,
        now: Date = .now,
        calendar: Calendar = .current
    ) {
        #if DEBUG
        guard let fixture = fixture(in: environment) else { return }
        fixture.seedWatch(into: defaults, now: now, calendar: calendar)
        #endif
    }

    /// Fills the phone's in-memory store with the requested fixture, before any store reads it.
    @MainActor
    static func seedIfRequested(
        into container: ModelContainer,
        environment: [String: String] = ProcessInfo.processInfo.environment,
        now: Date = .now,
        calendar: Calendar = .current
    ) {
        #if DEBUG
        guard let fixture = fixture(in: environment) else { return }
        fixture.seed(into: container, now: now, calendar: calendar)
        #endif
    }
}

enum SeedFixture: String, CaseIterable {
    /// A full Today: tasks (one done), habits, written, voice and photo memos, and a few past days so
    /// the Month and memo history have something to show. Events come from the fake calendar
    /// (`KYO_FAKE_CALENDAR`), which the launch sets separately.
    case today

    /// Fixed ids so a UI test can open a seeded memo by its `memo-open-<id>` identifier.
    static let voiceMemoID = UUID(uuidString: "5EED0000-0000-4000-8000-000000000001")!
    static let writtenMemoID = UUID(uuidString: "5EED0000-0000-4000-8000-000000000002")!
    static let photoMemoID = UUID(uuidString: "5EED0000-0000-4000-8000-000000000003")!
}

#if DEBUG
extension SeedFixture {
    @MainActor
    func seed(into container: ModelContainer, now: Date, calendar: Calendar) {
        switch self {
        case .today: seedToday(into: container, now: now, calendar: calendar)
        }
    }

    @MainActor
    func seedWatch(into defaults: UserDefaults, now: Date, calendar: Calendar) {
        switch self {
        case .today: seedWatchToday(into: defaults, now: now, calendar: calendar)
        }
    }

    /// Days and times relative to the launch's Today.
    private struct Days {
        let calendar: Calendar
        let today: Date

        init(now: Date, calendar: Calendar) {
            self.calendar = calendar
            today = calendar.startOfDay(for: now)
        }

        func date(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: today) ?? today }
        func day(_ offset: Int) -> TaskCompletionDay { TaskCompletionDay(date: date(offset), calendar: calendar) }
        func at(_ hour: Int, _ minute: Int, daysAgo: Int = 0) -> Date {
            calendar.date(bySettingHour: hour, minute: minute, second: 0, of: date(-daysAgo)) ?? today
        }
    }

    private func tasks(_ days: Days) -> [DailyTask] {
        [
            DailyTask(text: "Book flights for the spring trip", creationOrder: 1, isComplete: true, completedOn: days.day(0)),
            DailyTask(text: "Reply to Sam about the venue", creationOrder: 2),
            DailyTask(text: "Pick up the dry cleaning", creationOrder: 3),
            DailyTask(text: "Draft the quarterly review outline", creationOrder: 4),
            DailyTask(text: "Renew the library books", creationOrder: 5, isComplete: true, completedOn: days.day(-1)),
            DailyTask(text: "Call the plumber", creationOrder: 6, isComplete: true, completedOn: days.day(-3)),
        ]
    }

    private func habits(_ days: Days) -> [Habit] {
        [
            Habit(name: "Read 20 pages", order: 1, checkOffs: [days.day(-1), days.day(-2), days.day(-3), days.day(-5)],
                  createdOn: days.day(-14)),
            Habit(name: "Morning walk", order: 2, checkOffs: [days.day(0), days.day(-1), days.day(-2)],
                  createdOn: days.day(-14)),
        ]
    }

    @MainActor
    private func seedWatchToday(into defaults: UserDefaults, now: Date, calendar: Calendar) {
        let days = Days(now: now, calendar: calendar)
        UserDefaultsTaskContent(userDefaults: defaults, key: TaskListStore.storageKey).save(tasks(days))
        UserDefaultsHabitContent(userDefaults: defaults, key: HabitListStore.storageKey).save(habits(days))
        let snapshot = MemoListSnapshot(revision: 1, memos: [
            WatchMemo(id: Self.writtenMemoID, day: days.day(0), createdAt: days.at(8, 5), kind: .written, title: "Garden plans for spring"),
            WatchMemo(id: Self.voiceMemoID, day: days.day(0), createdAt: days.at(9, 40), kind: .voice, title: "Venue and catering",
                      voiceState: .transcribed, duration: SeedAudio.duration),
            WatchMemo(id: Self.photoMemoID, day: days.day(0), createdAt: days.at(10, 15), kind: .written, title: Memo.photoOnlyTitle,
                      photoCount: 1, isPhotoOnly: true),
        ])
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: WatchMemoList.storageKey)
        }
    }

    @MainActor
    private func seedToday(into container: ModelContainer, now: Date, calendar: Calendar) {
        let days = Days(now: now, calendar: calendar)
        func completion(_ offset: Int) -> TaskCompletionDay { days.day(offset) }
        func at(_ hour: Int, _ minute: Int, daysAgo: Int = 0) -> Date { days.at(hour, minute, daysAgo: daysAgo) }

        SwiftDataTaskContent(modelContainer: container).save(tasks(days))
        SwiftDataHabitContent(modelContainer: container).save(habits(days))

        let context = container.mainContext
        context.insert(MemoRecord(
            id: Self.writtenMemoID, kind: .written, createdAt: at(8, 5), day: completion(0),
            text: "Garden plans for spring\nRaised beds along the fence, tomatoes by the south wall, and ask Sam about the spare trellis."
        ))

        let voice = MemoRecord(
            id: Self.voiceMemoID, kind: .voice, createdAt: at(9, 40), day: completion(0),
            text: "Remember to send the venue deposit before Friday, and check whether the caterer can do a vegetarian option for twelve.",
            durationSeconds: SeedAudio.duration, transcriptState: .transcribed
        )
        voice.title = "Venue and catering"
        voice.titleIsUserSet = true
        context.insert(voice)
        let audio = MemoAudioRecord(data: SeedAudio.make())
        context.insert(audio)
        audio.memo = voice

        let photoOnly = MemoRecord(id: Self.photoMemoID, kind: .written, createdAt: at(10, 15), day: completion(0), text: "")
        context.insert(photoOnly)
        if let photo = SeedPhoto.make() {
            let stored = MemoPhotoRecord(id: photo.id, order: 0, data: photo.data, thumbnail: photo.thumbnail)
            context.insert(stored)
            stored.memo = photoOnly
        }

        context.insert(MemoRecord(
            kind: .written, createdAt: at(18, 20, daysAgo: 1), day: completion(-1),
            text: "Book club picks\nThe next three: a short novel, a history of maps, and something funny."
        ))
        context.insert(MemoRecord(
            kind: .written, createdAt: at(12, 0, daysAgo: 3), day: completion(-3),
            text: "The plumber said the valve under the sink needs replacing next month."
        ))
        try? context.save()
    }
}

/// A few seconds of soft tones in AAC, so a seeded Voice memo plays like a recorded one.
enum SeedAudio {
    static let duration: TimeInterval = 6

    static func make() -> Data {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("kyo-seed-\(UUID().uuidString).m4a")
        defer { try? FileManager.default.removeItem(at: url) }
        let sampleRate = 44_100.0
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(sampleRate * duration)),
              let samples = buffer.floatChannelData?[0]
        else { return Data() }
        buffer.frameLength = buffer.frameCapacity
        // Two notes in turn under a slow swell, so the player's progress is audible.
        for frame in 0..<Int(buffer.frameLength) {
            let time = Double(frame) / sampleRate
            let note = Int(time * 2) % 2 == 0 ? 440.0 : 523.25
            let envelope = 0.5 - 0.5 * cos(2 * .pi * time * 2)
            samples[frame] = Float(0.2 * envelope * sin(2 * .pi * note * time))
        }
        // The file is closed when it goes out of scope, which writes the AAC index.
        do {
            let file = try AVAudioFile(forWriting: url, settings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: sampleRate, AVNumberOfChannelsKey: 1,
            ])
            try file.write(from: buffer)
        } catch {
            return Data()
        }
        return (try? Data(contentsOf: url)) ?? Data()
    }
}

/// A drawn landscape standing in for a camera photo, stored the way the camera path stores one.
enum SeedPhoto {
    static func make() -> StoredPhoto? {
        let width = 1200, height = 900
        guard let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        // Photo content, not interface colour: sky, sun and two hills.
        context.setFillColor(CGColor(red: 0.62, green: 0.78, blue: 0.9, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.setFillColor(CGColor(red: 0.98, green: 0.85, blue: 0.5, alpha: 1))
        context.fillEllipse(in: CGRect(x: 820, y: 600, width: 160, height: 160))
        context.setFillColor(CGColor(red: 0.42, green: 0.6, blue: 0.38, alpha: 1))
        context.fillEllipse(in: CGRect(x: -300, y: -500, width: 1100, height: 900))
        context.setFillColor(CGColor(red: 0.3, green: 0.48, blue: 0.3, alpha: 1))
        context.fillEllipse(in: CGRect(x: 400, y: -600, width: 1200, height: 950))
        guard let image = context.makeImage() else { return nil }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return MemoPhotoEncoder.encode(data as Data)
    }
}
#endif