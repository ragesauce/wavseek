# WavSeek

A native macOS audio player with full waveform visualization, designed for analyzing long audio files like surveillance recordings.

## Features

- **Full Audio Playback**: Load and play audio files with standard controls (play, pause, stop)
- **Interactive Waveform Display**: Visual representation of the entire audio file with amplitude-based waveform
- **Click-to-Seek**: Click anywhere on the waveform to jump to that position in the audio
- **Real-time Playback Indicator**: Blue bar shows current playback position on the waveform
- **Long File Support**: Optimized for multi-hour audio files with efficient waveform generation
- **File Information**: Displays duration, sample rate, and channel count
- **Keyboard Shortcuts**: Cmd+O to open audio files

## Use Cases

- Analyzing surveillance audio recordings to quickly identify periods of activity vs. silence
- Audio editing and review workflows
- Finding specific sections in long recordings (lectures, meetings, interviews)
- Quality checking audio recordings

## Requirements

- macOS 13.0 or later
- Xcode 14.0 or later (for building)

## Building the Project

1. Open the project in Xcode:
   ```bash
   open WavSeek.xcodeproj
   ```

2. Select your development team in the project settings:
   - Click on the project in the navigator
   - Select the WavSeek target
   - Go to "Signing & Capabilities"
   - Select your team from the dropdown

3. Build and run (Cmd+R)

## How to Use

1. Launch WavSeek
2. Click "Open Audio File" or press Cmd+O
3. Select an audio file (supports all formats that AVFoundation can read: MP3, WAV, M4A, FLAC, etc.)
4. Wait for the waveform to generate (this happens in the background)
5. Click the play button to start playback
6. Click anywhere on the waveform to seek to that position
7. Use the controls to play, pause, or stop playback

## Architecture

The app is built with SwiftUI and follows MVVM architecture:

- **WavSeekApp.swift**: Main app entry point with menu commands
- **ContentView.swift**: Main UI layout and player interface
- **WaveformView.swift**: Interactive waveform visualization component
- **AudioPlayerController.swift**: Manages audio playback using AVAudioEngine
- **AudioFile.swift**: Model representing loaded audio files
- **WaveformGenerator.swift**: Generates waveform data from audio files

## Technical Details

### Waveform Generation

The app uses two methods for generating waveforms:

1. **Standard method**: Reads audio in chunks and extracts peak amplitude values
2. **Optimized method**: Uses Accelerate framework's vDSP for faster processing

Both methods downsample the audio to approximately 2000 samples for visualization, making it performant even with very large files.

### Audio Playback

Audio playback is handled via `AVAudioEngine` and `AVAudioPlayerNode`, providing:
- Low-latency playback
- Accurate seeking
- Real-time position tracking
- Support for all AVFoundation-compatible formats

## Future Enhancements

Possible improvements:
- Zoom controls for detailed waveform viewing
- Selection and loop playback
- Export selected portions
- Spectrum analyzer view
- Playback speed controls
- Bookmarks/markers
- Dark mode optimization

## License

This project is open source and available for modification and distribution.
