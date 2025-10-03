iOS / iPadOS notes

- Add two targets in Xcode:
  - iOS application target using `iOSApp/iOSApp.swift` and `iOSApp/Info.plist`
  - Keyboard Extension target using `KeyboardExtension/Info.plist` with principal class `KeyboardViewController`
- Capabilities:
  - App: Microphone usage description in Info.plist
  - Extension: RequestsOpenAccess true if you need network APIs; otherwise set false
- In-app deep integration from macOS code is not compiled for iOS; gate macOS-only files with `#if os(macOS)` if needed.
- Inspired by Superwhisper: minimal mic-first keyboard with live transcription and insert button.
