import SwiftUI
import SwiftData

@main
struct VoiceInkiOSApp: App {
    let container: ModelContainer
    
    @StateObject private var whisperState: WhisperStateiOS
    @StateObject private var permissionManager = PermissionManager()
    @StateObject private var keyboardDataManager = KeyboardDataManager()
    @StateObject private var settingsManager = SettingsManager()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    init() {
        do {
            let schema = Schema([
                TranscriptioniOS.self
            ])
            
            // Create app group container URL for shared data
            guard let appGroupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.voiceink.app") else {
                fatalError("Unable to access app group container")
            }
            
            // Configure SwiftData to use the app group location
            let storeURL = appGroupURL.appendingPathComponent("VoiceInkData.store")
            let modelConfiguration = ModelConfiguration(schema: schema, url: storeURL)
            
            container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            // Initialize services
            let whisperState = WhisperStateiOS(modelContext: container.mainContext)
            _whisperState = StateObject(wrappedValue: whisperState)
            
        } catch {
            fatalError("Failed to create ModelContainer: \(error.localizedDescription)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                MainTabView()
                    .environmentObject(whisperState)
                    .environmentObject(permissionManager)
                    .environmentObject(keyboardDataManager)
                    .environmentObject(settingsManager)
                    .modelContainer(container)
                    .onAppear {
                        permissionManager.checkPermissions()
                        keyboardDataManager.startMonitoring()
                    }
            } else {
                OnboardingViewiOS(hasCompletedOnboarding: $hasCompletedOnboarding)
                    .environmentObject(permissionManager)
                    .environmentObject(settingsManager)
            }
        }
    }
}

// Main tab view for the iOS app
struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            RecordingView()
                .tabItem {
                    Label("Record", systemImage: "mic.fill")
                }
                .tag(0)
            
            TranscriptionHistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
                .tag(1)
            
            SettingsViewiOS()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(2)
        }
    }
}