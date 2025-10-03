# VoiceInk iOS/iPadOS Implementation

This document describes the iOS and iPadOS implementation of VoiceInk, inspired by the Superwhisper iOS keyboard app.

## Overview

The iOS implementation consists of two main components:

1. **VoiceInk iOS App** - The main application for voice transcription
2. **VoiceInk Keyboard Extension** - A custom keyboard that can be used in any app

## Architecture

### Main App (`VoiceInkiOS/`)

The main app provides:
- Voice recording and transcription using on-device processing
- Transcription history with search and favorites
- Settings for language, model size, and privacy options
- Onboarding flow for permissions and keyboard setup

Key components:
- `VoiceInkiOSApp.swift` - Main app entry point with SwiftData setup
- `WhisperStateiOS.swift` - iOS-specific implementation of voice recording and transcription
- `RecordingView.swift` - Main recording interface with visual feedback
- `TranscriptionHistoryView.swift` - Browse and manage past transcriptions
- `SettingsViewiOS.swift` - Comprehensive settings and keyboard setup

### Keyboard Extension (`VoiceInkKeyboard/`)

The keyboard extension provides:
- Voice input capability in any text field
- Real-time transcription feedback
- Quick actions for common text formatting
- Access to recent transcriptions

Key components:
- `KeyboardViewController.swift` - Main keyboard controller with SwiftUI integration
- `KeyboardViewModel.swift` - Handles recording, transcription, and text insertion
- Custom UI inspired by Superwhisper's design

## Features

### 1. Voice Recording
- Tap-to-record interface with visual feedback
- Real-time audio level visualization
- Automatic silence detection
- Background noise reduction

### 2. Transcription
- On-device processing using Whisper models
- Multiple language support
- Configurable model sizes (tiny, base, small, medium)
- Real-time partial results during recording

### 3. Keyboard Extension
- Seamless integration with iOS keyboard system
- Voice input button with recording indicator
- Quick actions for quotes, lists, and formatting
- Recent transcription history
- Globe button for keyboard switching

### 4. Privacy & Security
- All processing happens on-device
- App Groups for secure data sharing
- Optional auto-deletion of transcriptions
- No external API calls or data transmission

### 5. User Experience
- Beautiful, modern UI with smooth animations
- Haptic feedback for interactions
- Dark mode support
- Comprehensive onboarding flow
- Keyboard setup instructions

## Data Sharing

The app and keyboard extension share data using App Groups (`group.com.voiceink.app`):
- Last transcription text and timestamp
- Transcription history (last 20 entries)
- User preferences and settings

## Permissions

Required permissions:
- **Microphone Access** - For recording audio
- **Speech Recognition** - For real-time transcription feedback
- **Full Access** (Keyboard) - For audio recording in the keyboard

## Building and Deployment

### Requirements
- Xcode 15.0+
- iOS 16.0+ deployment target
- Swift 5.9+

### Setup Instructions

1. Open the existing Xcode project
2. Add new targets:
   - iOS App target: "VoiceInkiOS"
   - Keyboard Extension target: "VoiceInkKeyboard"
3. Configure App Groups:
   - Add "group.com.voiceink.app" to both targets
4. Add framework dependencies:
   - whisper.xcframework (for transcription)
   - SwiftData (for data persistence)
5. Configure signing and capabilities
6. Build and run

### Integrating Whisper.cpp

The iOS implementation uses the same whisper.cpp framework as the macOS version:
- Use the existing whisper.xcframework
- Ensure it's embedded in the iOS app target
- Configure for iOS architectures (arm64)

## Testing

### On Device
1. Install the app on a physical iOS device
2. Grant microphone and speech recognition permissions
3. Enable the keyboard in Settings > General > Keyboard
4. Test voice input in various apps

### Features to Test
- Voice recording and transcription accuracy
- Keyboard extension functionality
- Data sharing between app and keyboard
- Permission flows
- Different model sizes and languages
- Transcription history and search

## Future Enhancements

- [ ] iPad-optimized UI with split view
- [ ] Shortcuts app integration
- [ ] Widget for quick recording
- [ ] Live transcription in keyboard
- [ ] Custom vocabulary and text replacements
- [ ] iCloud sync for transcription history
- [ ] Apple Watch companion app
- [ ] Focus mode integration

## Notes

This implementation follows iOS best practices and Apple's Human Interface Guidelines while taking inspiration from Superwhisper's excellent UX design for voice input keyboards.