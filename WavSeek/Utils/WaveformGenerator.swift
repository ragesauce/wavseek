import Foundation
import AVFoundation
import Accelerate

class WaveformGenerator {
    static func generateWaveform(url: URL, targetSamples: Int) async -> [Float] {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                guard let audioFile = try? AVAudioFile(forReading: url) else {
                    continuation.resume(returning: [])
                    return
                }

                let format = audioFile.processingFormat
                let totalFrames = AVAudioFrameCount(audioFile.length)

                // Calculate how many frames to read per sample
                let framesPerSample = max(1, Int(totalFrames) / targetSamples)
                let samplesCount = Int(totalFrames) / framesPerSample

                var samples: [Float] = []
                samples.reserveCapacity(samplesCount)

                // Read and process audio in chunks
                let bufferSize: AVAudioFrameCount = 4096
                guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: bufferSize) else {
                    continuation.resume(returning: [])
                    return
                }

                var currentSample: Float = 0
                var frameCount = 0
                var samplesInCurrentFrame = 0

                audioFile.framePosition = 0

                while audioFile.framePosition < Int64(totalFrames) {
                    do {
                        try audioFile.read(into: buffer)

                        guard let channelData = buffer.floatChannelData else {
                            continue
                        }

                        let frameLength = Int(buffer.frameLength)

                        // Process mono or take first channel if stereo
                        let channelDataPointer = channelData[0]

                        for i in 0..<frameLength {
                            let sample = abs(channelDataPointer[i])
                            currentSample = max(currentSample, sample)
                            samplesInCurrentFrame += 1

                            if samplesInCurrentFrame >= framesPerSample {
                                samples.append(currentSample)
                                currentSample = 0
                                samplesInCurrentFrame = 0
                            }

                            frameCount += 1
                        }

                        if buffer.frameLength < bufferSize {
                            break
                        }
                    } catch {
                        print("Error reading audio file: \(error)")
                        break
                    }
                }

                // Add the last sample if there's any remaining
                if samplesInCurrentFrame > 0 {
                    samples.append(currentSample)
                }

                continuation.resume(returning: samples)
            }
        }
    }

    // Alternative method: Generate waveform with downsampling using vDSP
    static func generateWaveformOptimized(url: URL, targetSamples: Int) async -> [Float] {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                guard let audioFile = try? AVAudioFile(forReading: url) else {
                    continuation.resume(returning: [])
                    return
                }

                let format = audioFile.processingFormat
                let totalFrames = AVAudioFrameCount(audioFile.length)

                guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalFrames) else {
                    continuation.resume(returning: [])
                    return
                }

                do {
                    try audioFile.read(into: buffer)

                    guard let channelData = buffer.floatChannelData?[0] else {
                        continuation.resume(returning: [])
                        return
                    }

                    let frameLength = Int(buffer.frameLength)
                    let samplingInterval = max(1, frameLength / targetSamples)

                    var samples: [Float] = []
                    samples.reserveCapacity(targetSamples)

                    var position = 0
                    while position < frameLength {
                        let endPosition = min(position + samplingInterval, frameLength)
                        let chunkSize = endPosition - position

                        var maxValue: Float = 0
                        vDSP_maxmgv(channelData + position, 1, &maxValue, vDSP_Length(chunkSize))

                        samples.append(maxValue)
                        position = endPosition
                    }

                    continuation.resume(returning: samples)
                } catch {
                    print("Error reading audio file: \(error)")
                    continuation.resume(returning: [])
                }
            }
        }
    }
}
