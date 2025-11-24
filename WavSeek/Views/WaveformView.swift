import SwiftUI

struct WaveformView: View {
    let samples: [Float]
    let currentTime: TimeInterval
    let duration: TimeInterval
    let onSeek: (TimeInterval) -> Void

    @State private var isDragging = false
    @State private var dragLocation: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Waveform bars
                Canvas { context, size in
                    drawWaveform(context: context, size: size)
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            isDragging = true
                            dragLocation = value.location.x
                            handleSeek(location: value.location.x, width: geometry.size.width)
                        }
                        .onEnded { value in
                            isDragging = false
                            handleSeek(location: value.location.x, width: geometry.size.width)
                        }
                )

                // Playback position indicator
                let progress = duration > 0 ? CGFloat(currentTime / duration) : 0
                let xPosition = isDragging ? dragLocation : progress * geometry.size.width

                Rectangle()
                    .fill(Color.blue)
                    .frame(width: 2)
                    .offset(x: xPosition)

                // Overlay showing current position during drag
                if isDragging {
                    VStack {
                        Text(formatTime(timeFromPosition(dragLocation, width: geometry.size.width)))
                            .font(.caption)
                            .padding(4)
                            .background(Color.black.opacity(0.7))
                            .foregroundColor(.white)
                            .cornerRadius(4)
                            .offset(x: dragLocation, y: -25)
                        Spacer()
                    }
                }
            }
        }
        .frame(height: 120)
        .background(Color.black.opacity(0.1))
        .cornerRadius(8)
    }

    private func drawWaveform(context: GraphicsContext, size: CGSize) {
        guard !samples.isEmpty else { return }

        let width = size.width
        let height = size.height
        let midHeight = height / 2
        let barWidth = width / CGFloat(samples.count)

        for (index, sample) in samples.enumerated() {
            let x = CGFloat(index) * barWidth
            let normalizedSample = CGFloat(sample)
            let barHeight = normalizedSample * midHeight * 0.9 // 90% of half height for padding

            // Determine color based on playback position
            let sampleTime = (Double(index) / Double(samples.count)) * duration
            let color: Color = sampleTime <= currentTime ? .blue : .gray

            let rect = CGRect(
                x: x,
                y: midHeight - barHeight / 2,
                width: max(1, barWidth - 1),
                height: max(1, barHeight)
            )

            context.fill(
                Path(roundedRect: rect, cornerRadius: 1),
                with: .color(color)
            )
        }
    }

    private func handleSeek(location: CGFloat, width: CGFloat) {
        let time = timeFromPosition(location, width: width)
        onSeek(time)
    }

    private func timeFromPosition(_ position: CGFloat, width: CGFloat) -> TimeInterval {
        let progress = max(0, min(1, position / width))
        return TimeInterval(progress) * duration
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

struct WaveformView_Previews: PreviewProvider {
    static var previews: some View {
        WaveformView(
            samples: (0..<100).map { _ in Float.random(in: 0.1...1.0) },
            currentTime: 30,
            duration: 120,
            onSeek: { _ in }
        )
        .padding()
        .frame(width: 800, height: 150)
    }
}
