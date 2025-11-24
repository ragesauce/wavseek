import Foundation
import AVFoundation

struct AudioFile {
    let url: URL
    let duration: TimeInterval
    let sampleRate: Double
    let channelCount: Int
    let format: AVAudioFormat

    init?(url: URL) {
        guard let audioFile = try? AVAudioFile(forReading: url) else {
            return nil
        }

        self.url = url
        self.format = audioFile.processingFormat
        self.duration = Double(audioFile.length) / audioFile.processingFormat.sampleRate
        self.sampleRate = audioFile.processingFormat.sampleRate
        self.channelCount = Int(audioFile.processingFormat.channelCount)
    }

    var fileName: String {
        url.lastPathComponent
    }

    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
}
