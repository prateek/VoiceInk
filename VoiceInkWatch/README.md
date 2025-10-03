# VoiceInk Watch App

## Overview

The VoiceInk Watch app extends the voice recording and transcription capabilities of VoiceInk to your Apple Watch. Built with SwiftUI and following Test-Driven Development (TDD) principles, the app provides a seamless experience for recording audio on your wrist.

## Features

### Core Functionality
- **Quick Recording**: Start recording with a single tap on the large record button
- **Audio Level Visualization**: Real-time visual feedback shows recording levels
- **Transcription Management**: View, edit, and delete transcriptions directly on your watch
- **iPhone Sync**: Automatic synchronization with the iPhone app when connected
- **Offline Mode**: Full recording capability even when iPhone is not nearby

### User Interface
- **Minimalist Design**: Inspired by the Granola app with clean, focused interface
- **Haptic Feedback**: Tactile feedback for recording start/stop
- **Complications**: Quick access from watch face with multiple complication styles

### Technical Features
- **WatchConnectivity**: Seamless communication between watch and iPhone
- **Local Storage**: Transcriptions saved locally on watch for offline access
- **Background Processing**: Efficient battery usage with optimized processing

## Architecture

### Manager Classes
1. **WatchConnectivityManager**: Handles all communication with the iPhone app
2. **WatchRecordingManager**: Manages audio recording functionality
3. **WatchTranscriptionManager**: Handles transcription storage and synchronization

### Views
1. **RecordingView**: Main recording interface with audio visualization
2. **TranscriptionsListView**: List of all transcriptions with sync status
3. **TranscriptionDetailView**: Full view of individual transcriptions
4. **SettingsView**: App configuration and preferences

### Models
- **WatchTranscription**: Core data model for transcriptions
- **TranscriptionSource**: Enum indicating local vs phone origin
- **TranscriptionStatus**: Processing state management

## Testing

The app was built using TDD with comprehensive test coverage:

### Unit Tests
- `WatchConnectivityManagerTests`: Tests for iPhone communication
- `WatchRecordingManagerTests`: Audio recording functionality tests
- `WatchTranscriptionManagerTests`: Transcription management tests

### Integration Tests
- `IntegrationTests`: End-to-end workflow testing
- Performance tests for large datasets
- Error handling and edge case coverage

## Usage

### Recording Audio
1. Open the app or tap the complication
2. Tap the large red record button
3. Speak your message
4. Tap the stop button (square icon)
5. Transcription will process automatically

### Managing Transcriptions
- Swipe up to view transcriptions list
- Tap any transcription to view details
- Sync icon shows unsynced transcriptions
- Delete by swiping left or using detail view

### Settings
- Auto-sync: Automatically sync with iPhone when connected
- Haptic feedback: Enable/disable tactile feedback
- Keep local copy: Retain transcriptions on watch after sync

## Complications

Multiple complication families are supported:
- Circular Small: Simple microphone icon
- Modular Large: Full text display
- Graphic Corner: Modern corner display
- Graphic Rectangular: Detailed information display

## Privacy

- Microphone permission required for recording
- All transcriptions stored locally until synced
- No data leaves device without explicit sync action

## Requirements

- watchOS 8.0 or later
- Apple Watch Series 3 or later
- iPhone with VoiceInk app installed for sync features

## Development

To run tests:
```bash
xcodebuild test -scheme VoiceInkWatch -destination 'platform=watchOS Simulator,name=Apple Watch Series 8 - 45mm'
```

## Future Enhancements

- [ ] Local Whisper processing on Apple Watch Ultra
- [ ] Voice commands for hands-free operation
- [ ] Custom recording quality settings
- [ ] Export transcriptions to other apps
- [ ] Rich notifications with transcription preview