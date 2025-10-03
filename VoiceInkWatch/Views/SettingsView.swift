import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var connectivityManager: WatchConnectivityManager
    @EnvironmentObject var transcriptionManager: WatchTranscriptionManager
    
    @AppStorage("autoSync") private var autoSync = true
    @AppStorage("hapticFeedback") private var hapticFeedback = true
    @AppStorage("keepLocalCopy") private var keepLocalCopy = true
    
    @State private var showingClearConfirmation = false
    
    var body: some View {
        List {
            Section("Connection") {
                HStack {
                    Image(systemName: "iphone")
                    Text("Phone Status")
                    Spacer()
                    Text(connectivityManager.isPhoneConnected ? "Connected" : "Disconnected")
                        .foregroundColor(connectivityManager.isPhoneConnected ? .green : .orange)
                        .font(.caption)
                }
                
                Toggle(isOn: $autoSync) {
                    Label("Auto Sync", systemImage: "arrow.triangle.2.circlepath")
                }
            }
            
            Section("Recording") {
                Toggle(isOn: $hapticFeedback) {
                    Label("Haptic Feedback", systemImage: "hand.tap")
                }
                
                Toggle(isOn: $keepLocalCopy) {
                    Label("Keep Local Copy", systemImage: "square.and.arrow.down")
                }
            }
            
            Section("Storage") {
                HStack {
                    Text("Transcriptions")
                    Spacer()
                    Text("\(transcriptionManager.transcriptions.count)")
                        .foregroundColor(.secondary)
                }
                
                Button(role: .destructive) {
                    showingClearConfirmation = true
                } label: {
                    Label("Clear All Transcriptions", systemImage: "trash")
                        .foregroundColor(.red)
                }
            }
            
            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
                
                Link(destination: URL(string: "https://voiceink.app")!) {
                    HStack {
                        Label("VoiceInk Website", systemImage: "safari")
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .font(.caption)
                    }
                }
            }
        }
        .navigationTitle("Settings")
        .confirmationDialog("Clear All Transcriptions?", isPresented: $showingClearConfirmation) {
            Button("Clear All", role: .destructive) {
                transcriptionManager.deleteAllTranscriptions()
            }
        } message: {
            Text("This will delete all local transcriptions. This action cannot be undone.")
        }
    }
}