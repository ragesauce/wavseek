import Foundation
import AVFoundation
import Combine

class AudioPlayerController: ObservableObject {
    @Published var audioFile: AudioFile?
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var volume: Float = 0.5
    @Published var waveformSamples: [Float] = []
    @Published var isLoadingWaveform = false

    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var audioFilePlayer: AVAudioFile?
    private var displayLink: Timer?

    init() {
        setupAudioSession()
    }

    private func setupAudioSession() {
        // Configure audio session for playback
        #if os(macOS)
        // macOS doesn't require audio session configuration
        #endif
    }

    func loadAudioFile(url: URL) {
        reset()

        guard let file = AudioFile(url: url) else {
            print("Failed to load audio file")
            return
        }

        self.audioFile = file

        // Setup audio engine
        setupAudioEngine(url: url)

        // Generate waveform in background
        generateWaveform(url: url)
    }

    private func setupAudioEngine(url: URL) {
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()

        guard let engine = audioEngine,
              let player = playerNode,
              let audioFile = try? AVAudioFile(forReading: url) else {
            return
        }

        self.audioFilePlayer = audioFile

        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: audioFile.processingFormat)

        do {
            try engine.start()
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }

    func play() {
        guard let player = playerNode,
              let audioFile = audioFilePlayer else {
            return
        }

        if player.isPlaying {
            return
        }

        // Schedule audio buffer
        player.scheduleFile(audioFile, at: nil) { [weak self] in
            DispatchQueue.main.async {
                self?.isPlaying = false
                self?.stopDisplayLink()
            }
        }

        player.play()
        isPlaying = true
        startDisplayLink()
    }

    func pause() {
        guard let player = playerNode else { return }
        player.pause()
        isPlaying = false
        stopDisplayLink()
    }

    func stop() {
        guard let player = playerNode else { return }
        player.stop()
        isPlaying = false
        currentTime = 0
        stopDisplayLink()
    }

    func seek(to time: TimeInterval) {
        guard let audioFile = audioFile,
              let player = playerNode,
              let file = audioFilePlayer else {
            return
        }

        let wasPlaying = isPlaying
        player.stop()

        let sampleRate = audioFile.sampleRate
        let startFrame = AVAudioFramePosition(time * sampleRate)

        // Ensure we don't seek beyond file length
        let maxFrame = file.length
        let seekFrame = min(startFrame, maxFrame - 1)

        if seekFrame >= 0 && seekFrame < maxFrame {
            file.framePosition = seekFrame
            currentTime = time

            if wasPlaying {
                play()
            }
        }
    }

    private func startDisplayLink() {
        stopDisplayLink()
        displayLink = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.updateCurrentTime()
        }
    }

    private func stopDisplayLink() {
        displayLink?.invalidate()
        displayLink = nil
    }

    private func updateCurrentTime() {
        guard let player = playerNode,
              let audioFile = audioFile,
              let nodeTime = player.lastRenderTime,
              let playerTime = player.playerTime(forNodeTime: nodeTime) else {
            return
        }

        currentTime = Double(playerTime.sampleTime) / audioFile.sampleRate
    }

    private func generateWaveform(url: URL) {
        isLoadingWaveform = true

        Task {
            let samples = await WaveformGenerator.generateWaveform(url: url, targetSamples: 2000)

            await MainActor.run {
                self.waveformSamples = samples
                self.isLoadingWaveform = false
            }
        }
    }

    private func reset() {
        stop()
        playerNode = nil
        audioEngine?.stop()
        audioEngine = nil
        audioFilePlayer = nil
        audioFile = nil
        waveformSamples = []
        currentTime = 0
    }

    deinit {
        reset()
    }
}
