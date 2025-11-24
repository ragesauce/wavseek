import SwiftUI

struct ContentView: View {
    @StateObject private var playerController = AudioPlayerController()
    @State private var showingFilePicker = false

    var body: some View {
        VStack(spacing: 0) {
            // Title bar area
            HStack {
                Text("WavSeek")
                    .font(.title2)
                    .fontWeight(.semibold)

                Spacer()

                if let audioFile = playerController.audioFile {
                    Text(audioFile.fileName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            .padding()
            .background(Color(NSColor.windowBackgroundColor))

            Divider()

            // Main content area
            if playerController.audioFile == nil {
                // Empty state
                VStack(spacing: 20) {
                    Spacer()

                    Image(systemName: "waveform")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)

                    Text("No Audio File Loaded")
                        .font(.title3)
                        .foregroundColor(.secondary)

                    Button(action: { showingFilePicker = true }) {
                        Label("Open Audio File", systemImage: "folder")
                            .font(.body)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.borderedProminent)

                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                // Player view
                VStack(spacing: 20) {
                    // File info
                    if let audioFile = playerController.audioFile {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Duration:")
                                    .foregroundColor(.secondary)
                                Text(audioFile.formattedDuration)
                                    .fontWeight(.medium)

                                Spacer()

                                Text("Sample Rate:")
                                    .foregroundColor(.secondary)
                                Text("\(Int(audioFile.sampleRate)) Hz")
                                    .fontWeight(.medium)

                                Spacer()

                                Text("Channels:")
                                    .foregroundColor(.secondary)
                                Text("\(audioFile.channelCount)")
                                    .fontWeight(.medium)
                            }
                            .font(.caption)
                        }
                        .padding()
                        .background(Color.secondary.opacity(0.1))
                        .cornerRadius(8)
                    }

                    // Waveform display
                    VStack(spacing: 8) {
                        if playerController.isLoadingWaveform {
                            ProgressView("Generating waveform...")
                                .frame(height: 120)
                        } else if !playerController.waveformSamples.isEmpty {
                            WaveformView(
                                samples: playerController.waveformSamples,
                                currentTime: playerController.currentTime,
                                duration: playerController.audioFile?.duration ?? 0,
                                onSeek: { time in
                                    playerController.seek(to: time)
                                }
                            )
                        } else {
                            Rectangle()
                                .fill(Color.secondary.opacity(0.2))
                                .frame(height: 120)
                                .cornerRadius(8)
                                .overlay(
                                    Text("No waveform data")
                                        .foregroundColor(.secondary)
                                )
                        }

                        // Time display
                        HStack {
                            Text(formatTime(playerController.currentTime))
                                .font(.caption)
                                .monospacedDigit()

                            Spacer()

                            if let duration = playerController.audioFile?.duration {
                                Text(formatTime(duration))
                                    .font(.caption)
                                    .monospacedDigit()
                            }
                        }
                        .foregroundColor(.secondary)
                    }

                    Spacer()

                    // Playback controls
                    HStack(spacing: 30) {
                        // Stop button
                        Button(action: { playerController.stop() }) {
                            Image(systemName: "stop.fill")
                                .font(.title2)
                        }
                        .buttonStyle(.plain)
                        .disabled(playerController.currentTime == 0)

                        // Play/Pause button
                        Button(action: {
                            if playerController.isPlaying {
                                playerController.pause()
                            } else {
                                playerController.play()
                            }
                        }) {
                            Image(systemName: playerController.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                .font(.system(size: 50))
                        }
                        .buttonStyle(.plain)

                        // Open file button
                        Button(action: { showingFilePicker = true }) {
                            Image(systemName: "folder")
                                .font(.title2)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.bottom, 20)
                }
                .padding()
            }
        }
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [.audio],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let files):
                if let url = files.first {
                    playerController.loadAudioFile(url: url)
                }
            case .failure(let error):
                print("Error selecting file: \(error)")
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .openAudioFile)) { _ in
            showingFilePicker = true
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .frame(width: 800, height: 600)
    }
}
