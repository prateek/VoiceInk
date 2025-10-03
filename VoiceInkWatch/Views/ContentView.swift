import SwiftUI

struct ContentView: View {
    @EnvironmentObject var connectivityManager: WatchConnectivityManager
    @EnvironmentObject var recordingManager: WatchRecordingManager
    @EnvironmentObject var transcriptionManager: WatchTranscriptionManager
    
    @State private var selectedTab: Tab = .record
    
    enum Tab {
        case record
        case transcriptions
        case settings
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            RecordingView()
                .tag(Tab.record)
            
            TranscriptionsListView()
                .tag(Tab.transcriptions)
            
            SettingsView()
                .tag(Tab.settings)
        }
        .tabViewStyle(.verticalPage)
        .onAppear {
            connectivityManager.activateSession { _ in
                // Session activated
            }
        }
    }
}