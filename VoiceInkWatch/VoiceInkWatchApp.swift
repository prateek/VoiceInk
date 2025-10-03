import SwiftUI

@main
struct VoiceInkWatchApp: App {
    @StateObject private var connectivityManager = WatchConnectivityManager()
    @StateObject private var recordingManager = WatchRecordingManager()
    @StateObject private var transcriptionManager = WatchTranscriptionManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(connectivityManager)
                .environmentObject(recordingManager)
                .environmentObject(transcriptionManager)
        }
    }
}