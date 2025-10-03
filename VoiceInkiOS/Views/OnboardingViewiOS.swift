import SwiftUI

struct OnboardingViewiOS: View {
    @Binding var hasCompletedOnboarding: Bool
    @EnvironmentObject var permissionManager: PermissionManager
    @State private var currentPage = 0
    
    var body: some View {
        TabView(selection: $currentPage) {
            WelcomePage()
                .tag(0)
            
            FeaturesPage()
                .tag(1)
            
            PermissionsPage()
                .tag(2)
            
            KeyboardSetupPage()
                .tag(3)
            
            GetStartedPage(hasCompletedOnboarding: $hasCompletedOnboarding)
                .tag(4)
        }
        .tabViewStyle(PageTabViewStyle())
        .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
        .ignoresSafeArea()
    }
}

struct WelcomePage: View {
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "waveform")
                .font(.system(size: 100))
                .foregroundColor(.accentColor)
                .symbolEffect(.pulse)
            
            VStack(spacing: 16) {
                Text("Welcome to VoiceInk")
                    .font(.largeTitle)
                    .bold()
                
                Text("Turn your voice into text instantly")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            VStack(spacing: 8) {
                Text("Swipe to continue")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Image(systemName: "chevron.right.2")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.bottom, 50)
        }
        .padding()
    }
}

struct FeaturesPage: View {
    let features = [
        Feature(icon: "mic.fill", title: "Voice to Text", description: "Transcribe your voice with incredible accuracy"),
        Feature(icon: "keyboard", title: "Keyboard Extension", description: "Use voice input in any app with our custom keyboard"),
        Feature(icon: "lock.shield.fill", title: "100% Private", description: "All processing happens on your device"),
        Feature(icon: "bolt.fill", title: "Lightning Fast", description: "Real-time transcription with minimal delay")
    ]
    
    var body: some View {
        VStack(spacing: 40) {
            VStack(spacing: 16) {
                Text("Powerful Features")
                    .font(.largeTitle)
                    .bold()
                
                Text("Everything you need for voice transcription")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 80)
            
            VStack(spacing: 24) {
                ForEach(features, id: \.title) { feature in
                    HStack(spacing: 20) {
                        Image(systemName: feature.icon)
                            .font(.title)
                            .foregroundColor(.accentColor)
                            .frame(width: 50)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(feature.title)
                                .font(.headline)
                            Text(feature.description)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        
                        Spacer()
                    }
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding()
    }
}

struct PermissionsPage: View {
    @EnvironmentObject var permissionManager: PermissionManager
    
    var body: some View {
        VStack(spacing: 40) {
            VStack(spacing: 16) {
                Image(systemName: "shield.checkerboard")
                    .font(.system(size: 80))
                    .foregroundColor(.accentColor)
                
                Text("Permissions")
                    .font(.largeTitle)
                    .bold()
                
                Text("VoiceInk needs your permission to access the microphone and speech recognition")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 80)
            
            VStack(spacing: 20) {
                PermissionRequestButton(
                    title: "Microphone Access",
                    description: "Required to record your voice",
                    isGranted: permissionManager.hasMicrophoneAccess,
                    action: permissionManager.requestMicrophoneAccess
                )
                
                PermissionRequestButton(
                    title: "Speech Recognition",
                    description: "Enables real-time transcription feedback",
                    isGranted: permissionManager.hasSpeechRecognitionAccess,
                    action: permissionManager.requestSpeechRecognitionAccess
                )
            }
            .padding(.horizontal)
            
            Spacer()
            
            Text("You can change these permissions later in Settings")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.bottom, 50)
        }
        .padding()
    }
}

struct KeyboardSetupPage: View {
    var body: some View {
        VStack(spacing: 40) {
            VStack(spacing: 16) {
                Image(systemName: "keyboard")
                    .font(.system(size: 80))
                    .foregroundColor(.accentColor)
                
                Text("Keyboard Extension")
                    .font(.largeTitle)
                    .bold()
                
                Text("Use VoiceInk in any app with our custom keyboard")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 80)
            
            VStack(alignment: .leading, spacing: 20) {
                SetupStep(number: 1, text: "After setup, go to Settings")
                SetupStep(number: 2, text: "Navigate to General > Keyboard")
                SetupStep(number: 3, text: "Add VoiceInk keyboard")
                SetupStep(number: 4, text: "Enable 'Allow Full Access'")
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            VStack(spacing: 8) {
                Image(systemName: "info.circle")
                    .font(.title2)
                    .foregroundColor(.secondary)
                
                Text("You can set this up later from the app settings")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.bottom, 50)
        }
        .padding()
    }
}

struct GetStartedPage: View {
    @Binding var hasCompletedOnboarding: Bool
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 100))
                .foregroundColor(.green)
                .symbolEffect(.bounce)
            
            VStack(spacing: 16) {
                Text("You're All Set!")
                    .font(.largeTitle)
                    .bold()
                
                Text("Start using VoiceInk to transcribe your voice")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            Button(action: {
                withAnimation {
                    hasCompletedOnboarding = true
                }
            }) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 50)
        }
        .padding()
    }
}

// Helper Views
struct Feature: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let description: String
}

struct PermissionRequestButton: View {
    let title: String
    let description: String
    let isGranted: Bool
    let action: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isGranted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.green)
                } else {
                    Button("Allow") {
                        action()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .background(Color(UIColor.systemGray6))
            .cornerRadius(12)
        }
    }
}

struct SetupStep: View {
    let number: Int
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Text("\(number)")
                .font(.headline)
                .foregroundColor(.white)
                .frame(width: 30, height: 30)
                .background(Circle().fill(Color.accentColor))
            
            Text(text)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
        }
    }
}