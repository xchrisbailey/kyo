import AVFoundation
import Bedrock
import Observation
import SwiftUI

/// Plays a **Voice memo**'s stored audio for the open memo's pinned player.
///
/// Building one does nothing, so the bar's `@State` can hold it however often it evaluates its
/// initial value: the audio and its session are touched only from `load` and `togglePlayback`.
@MainActor
@Observable
final class MemoAudioPlayer {
    private(set) var isPlaying = false
    private(set) var position: TimeInterval = 0
    private(set) var duration: TimeInterval = 0
    private(set) var canPlay = false
    /// Whether the scrubber is being dragged. While it is, the scrubber shows `scrubPosition`
    /// instead of playback, and nothing seeks until the drag ends.
    private(set) var isScrubbing = false
    private var scrubPosition: TimeInterval = 0

    /// The scrubber's value: the dragged position while scrubbing, playback otherwise. A write moves
    /// only the dragged position; `endScrubbing()` seeks to it.
    var shownPosition: TimeInterval {
        get { isScrubbing ? scrubPosition : position }
        set { scrubPosition = newValue }
    }

    func beginScrubbing() {
        scrubPosition = position
        isScrubbing = true
    }

    func endScrubbing() {
        seek(to: scrubPosition)
        isScrubbing = false
    }

    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private var progressTask: Task<Void, Never>?

    func load(_ data: Data?, fallbackDuration: TimeInterval) {
        stop()
        duration = fallbackDuration
        guard let data, let player = try? AVAudioPlayer(data: data) else {
            canPlay = false
            return
        }
        player.prepareToPlay()
        self.player = player
        duration = max(player.duration, 0)
        position = 0
        canPlay = true
    }

    func togglePlayback() {
        guard let player else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
            progressTask?.cancel()
            return
        }
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        try? AVAudioSession.sharedInstance().setActive(true)
        if position >= duration { player.currentTime = 0 }
        guard player.play() else { return }
        isPlaying = true
        startReportingProgress()
    }

    func seek(to time: TimeInterval) {
        let clamped = min(max(0, time), duration)
        player?.currentTime = clamped
        position = clamped
    }

    /// Stops playback and releases the audio. The open memo calls this when it closes.
    func stop() {
        progressTask?.cancel()
        player?.stop()
        player = nil
        isPlaying = false
        position = 0
        canPlay = false
    }

    private func startReportingProgress() {
        progressTask?.cancel()
        progressTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                guard let self, let player = self.player else { return }
                if player.isPlaying {
                    self.position = player.currentTime
                } else if self.isPlaying {
                    // Played to the end.
                    self.isPlaying = false
                    self.position = self.duration
                    return
                } else {
                    return
                }
            }
        }
    }
}

/// The open Voice memo's player, pinned to the bottom of its card: play/pause and a scrubber.
struct MemoAudioPlayerBar: View {
    @Environment(\.theme) private var theme
    @Environment(\.displayScale) private var displayScale
    let loadAudio: () -> Data?
    let duration: TimeInterval

    @State private var player = MemoAudioPlayer()
    @ScaledMetric(relativeTo: .title3) private var solidSide: CGFloat = 44
    /// The glass button style pads its label, so the label is smaller than the circle drawn.
    @ScaledMetric(relativeTo: .title3) private var glassLabelSide: CGFloat = 30

    var body: some View {
        HStack(spacing: Space.s3) {
            playButton

            VStack(spacing: 2) {
                Slider(
                    value: $player.shownPosition,
                    in: 0...max(player.duration, 1)
                ) { editing in
                    if editing {
                        player.beginScrubbing()
                    } else {
                        player.endScrubbing()
                    }
                }
                .tint(theme.accent)
                .disabled(!player.canPlay)
                .accessibilityLabel("Playback position")
                .accessibilityValue("\(Memo.formattedDuration(player.shownPosition)) of \(Memo.formattedDuration(player.duration))")
                HStack {
                    Text(Memo.formattedDuration(player.shownPosition))
                    Spacer()
                    Text("-" + Memo.formattedDuration(max(0, player.duration - player.shownPosition)))
                }
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(theme.secondaryText)
                .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Space.s5)
        .padding(.vertical, Space.s3)
        .frame(maxWidth: .infinity)
        .background { theme.barBackground }
        .overlay(alignment: .top) { separator }
        // A theme with its own bar color keeps it, edge to edge; the others float on Liquid Glass,
        // whose bottom corners follow the sheet's and whose top corners keep the large radius.
        .glassEffect(isGlass ? .regular : .identity, in: .rect(corners: .concentric(minimum: .fixed(Radius.lg))))
        .padding([.horizontal, .bottom], isGlass ? Space.s3 : 0)
        .onAppear { player.load(loadAudio(), fallbackDuration: duration) }
        .onDisappear { player.stop() }
    }

    private var isGlass: Bool {
        theme.barBackground == nil
    }

    /// Glass goes only on a glass bar: on a theme's opaque bar the button stays a solid circle.
    @ViewBuilder
    private var playButton: some View {
        let side = isGlass ? glassLabelSide : solidSide
        let button = Button(action: player.togglePlayback) {
            Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                .font(.title3.weight(.semibold))
                .foregroundStyle(theme.onAccentText)
                .frame(width: side, height: side)
        }
        Group {
            if isGlass {
                button
                    .buttonStyle(.glassProminent)
                    .buttonBorderShape(.circle)
                    .tint(theme.accent)
            } else {
                button
                    .background(theme.accent, in: .circle)
                    .contentShape(.circle)
                    .buttonStyle(.plain)
                    .opacity(player.canPlay ? 1 : 0.4)
            }
        }
        .disabled(!player.canPlay)
        .accessibilityLabel(player.isPlaying ? "Pause" : "Play")
        .accessibilityIdentifier("memo-audio-play")
    }

    /// A line in the theme's separator color over its bar color. Liquid Glass draws its own edge.
    @ViewBuilder
    private var separator: some View {
        if theme.barBackground != nil {
            Rectangle()
                .fill(theme.separator)
                .frame(height: 1 / displayScale)
        }
    }
}
