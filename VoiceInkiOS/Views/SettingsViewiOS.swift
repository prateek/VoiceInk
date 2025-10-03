import SwiftUI

struct SettingsViewiOS: View {
    @EnvironmentObject var settingsManager: SettingsManager
    @EnvironmentObject var permissionManager: PermissionManager
    @Environment(\.dismiss) private var dismiss
    
    @AppStorage("transcriptionLanguage") private var transcriptionLanguage = "en"
    @AppStorage("autoDeleteTranscriptions") private var autoDeleteTranscriptions = false
    @AppStorage("deleteAfterDays") private var deleteAfterDays = 7
    @AppStorage("enableHapticFeedback") private var enableHapticFeedback = true
    @AppStorage("modelSize") private var modelSize = "base"
    @AppStorage("enablePunctuation") private var enablePunctuation = true
    @AppStorage("enableAutoCapitalization") private var enableAutoCapitalization = true
    
    var body: some View {
        NavigationView {
            Form {
                // Permissions Section
                Section {
                    PermissionRow(
                        title: "Microphone Access",
                        isGranted: permissionManager.hasMicrophoneAccess,
                        action: permissionManager.requestMicrophoneAccess
                    )
                    
                    PermissionRow(
                        title: "Speech Recognition",
                        isGranted: permissionManager.hasSpeechRecognitionAccess,
                        action: permissionManager.requestSpeechRecognitionAccess
                    )
                    
                    NavigationLink(destination: KeyboardSetupView()) {
                        HStack {
                            Label("Keyboard Setup", systemImage: "keyboard")
                            Spacer()
                            if permissionManager.isKeyboardEnabled {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                } header: {
                    Text("Permissions")
                } footer: {
                    Text("VoiceInk requires microphone access to record audio and speech recognition to provide real-time feedback.")
                }
                
                // Transcription Settings
                Section {
                    Picker("Language", selection: $transcriptionLanguage) {
                        Text("English").tag("en")
                        Text("Spanish").tag("es")
                        Text("French").tag("fr")
                        Text("German").tag("de")
                        Text("Italian").tag("it")
                        Text("Portuguese").tag("pt")
                        Text("Dutch").tag("nl")
                        Text("Russian").tag("ru")
                        Text("Chinese").tag("zh")
                        Text("Japanese").tag("ja")
                        Text("Korean").tag("ko")
                    }
                    
                    Picker("Model Size", selection: $modelSize) {
                        Text("Tiny (39 MB)").tag("tiny")
                        Text("Base (74 MB)").tag("base")
                        Text("Small (244 MB)").tag("small")
                        Text("Medium (769 MB)").tag("medium")
                    }
                    
                    Toggle("Auto-Punctuation", isOn: $enablePunctuation)
                    Toggle("Auto-Capitalization", isOn: $enableAutoCapitalization)
                } header: {
                    Text("Transcription")
                } footer: {
                    Text("Larger models provide better accuracy but require more storage and processing power.")
                }
                
                // Privacy Settings
                Section {
                    Toggle("Auto-Delete Transcriptions", isOn: $autoDeleteTranscriptions)
                    
                    if autoDeleteTranscriptions {
                        Picker("Delete After", selection: $deleteAfterDays) {
                            Text("1 Day").tag(1)
                            Text("3 Days").tag(3)
                            Text("7 Days").tag(7)
                            Text("30 Days").tag(30)
                        }
                    }
                    
                    Button(action: clearAllData) {
                        Label("Clear All Data", systemImage: "trash")
                            .foregroundColor(.red)
                    }
                } header: {
                    Text("Privacy")
                } footer: {
                    Text("All transcriptions are processed locally on your device. No data is sent to external servers.")
                }
                
                // Feedback Settings
                Section {
                    Toggle("Haptic Feedback", isOn: $enableHapticFeedback)
                } header: {
                    Text("Feedback")
                }
                
                // About Section
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundColor(.secondary)
                    }
                    
                    Link(destination: URL(string: "https://tryvoiceink.com/privacy")!) {
                        HStack {
                            Text("Privacy Policy")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Link(destination: URL(string: "https://tryvoiceink.com/terms")!) {
                        HStack {
                            Text("Terms of Service")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Link(destination: URL(string: "mailto:support@tryvoiceink.com")!) {
                        HStack {
                            Text("Contact Support")
                            Spacer()
                            Image(systemName: "envelope")
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("About")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func clearAllData() {
        // Clear all transcriptions and user data
        settingsManager.clearAllData()
    }
}

struct PermissionRow: View {
    let title: String
    let isGranted: Bool
    let action: () -> Void
    
    var body: some View {
        HStack {
            Label(title, systemImage: isGranted ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                .foregroundColor(isGranted ? .green : .orange)
            
            Spacer()
            
            if !isGranted {
                Button("Enable") {
                    action()
                }
                .buttonStyle(.bordered)
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            }
        }
    }
}

struct KeyboardSetupView: View {
    @EnvironmentObject var permissionManager: PermissionManager
    @State private var showingInstructions = false
    
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "keyboard")
                            .font(.largeTitle)
                            .foregroundColor(.accentColor)
                        
                        VStack(alignment: .leading) {
                            Text("VoiceInk Keyboard")
                                .font(.headline)
                            Text(permissionManager.isKeyboardEnabled ? "Enabled" : "Not Enabled")
                                .font(.caption)
                                .foregroundColor(permissionManager.isKeyboardEnabled ? .green : .orange)
                        }
                        
                        Spacer()
                    }
                    
                    Text("Use VoiceInk directly in any app with our custom keyboard extension.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
            }
            
            if !permissionManager.isKeyboardEnabled {
                Section {
                    Button(action: openKeyboardSettings) {
                        Label("Open Keyboard Settings", systemImage: "gear")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                } header: {
                    Text("Setup")
                } footer: {
                    Text("You'll need to enable VoiceInk in Settings > General > Keyboard > Keyboards")
                }
                
                Section {
                    ForEach(setupSteps.indices, id: \.self) { index in
                        HStack(alignment: .top) {
                            Text("\(index + 1).")
                                .font(.headline)
                                .foregroundColor(.accentColor)
                                .frame(width: 30)
                            
                            Text(setupSteps[index])
                                .font(.subheadline)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("Instructions")
                }
            } else {
                Section {
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.green)
                        
                        Text("Keyboard is enabled!")
                            .font(.headline)
                        
                        Text("You can now use VoiceInk in any app by switching to the VoiceInk keyboard.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
                
                Section {
                    Button(action: { showingInstructions = true }) {
                        Label("How to Use", systemImage: "questionmark.circle")
                    }
                } footer: {
                    Text("Tap the globe icon on your keyboard to switch to VoiceInk")
                }
            }
        }
        .navigationTitle("Keyboard Setup")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingInstructions) {
            KeyboardInstructionsView()
        }
    }
    
    private let setupSteps = [
        "Go to Settings > General > Keyboard > Keyboards",
        "Tap 'Add New Keyboard...'",
        "Select 'VoiceInk' from the list",
        "Tap 'VoiceInk - VoiceInk' to configure",
        "Enable 'Allow Full Access' for voice transcription",
        "Return to any app and tap the globe icon to switch keyboards"
    ]
    
    private func openKeyboardSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

struct KeyboardInstructionsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Using VoiceInk Keyboard")
                        .font(.title2)
                        .bold()
                    
                    VStack(alignment: .leading, spacing: 16) {
                        InstructionRow(
                            icon: "globe",
                            title: "Switch to VoiceInk",
                            description: "Tap and hold the globe icon on any keyboard, then select VoiceInk"
                        )
                        
                        InstructionRow(
                            icon: "mic.fill",
                            title: "Start Recording",
                            description: "Tap the microphone button to start voice input"
                        )
                        
                        InstructionRow(
                            icon: "stop.fill",
                            title: "Stop Recording",
                            description: "Tap the stop button when you're done speaking"
                        )
                        
                        InstructionRow(
                            icon: "text.insert",
                            title: "Insert Text",
                            description: "Review your transcription and tap 'Insert' to add it to your text"
                        )
                        
                        InstructionRow(
                            icon: "clock",
                            title: "Recent Transcriptions",
                            description: "Access your recent transcriptions from the keyboard"
                        )
                    }
                    .padding()
                    .background(Color(UIColor.systemGray6))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("How to Use")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct InstructionRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}