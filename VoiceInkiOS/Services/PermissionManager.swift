import Foundation
import AVFoundation
import Speech
import UIKit

@MainActor
class PermissionManager: ObservableObject {
    @Published var hasMicrophoneAccess = false
    @Published var hasSpeechRecognitionAccess = false
    @Published var isKeyboardEnabled = false
    
    init() {
        checkPermissions()
    }
    
    func checkPermissions() {
        // Check microphone permission
        switch AVAudioSession.sharedInstance().recordPermission {
        case .granted:
            hasMicrophoneAccess = true
        case .denied, .undetermined:
            hasMicrophoneAccess = false
        @unknown default:
            hasMicrophoneAccess = false
        }
        
        // Check speech recognition permission
        switch SFSpeechRecognizer.authorizationStatus() {
        case .authorized:
            hasSpeechRecognitionAccess = true
        case .denied, .notDetermined, .restricted:
            hasSpeechRecognitionAccess = false
        @unknown default:
            hasSpeechRecognitionAccess = false
        }
        
        // Check if keyboard is enabled
        checkKeyboardEnabled()
    }
    
    func requestMicrophoneAccess() {
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            Task { @MainActor in
                self?.hasMicrophoneAccess = granted
            }
        }
    }
    
    func requestSpeechRecognitionAccess() {
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            Task { @MainActor in
                self?.hasSpeechRecognitionAccess = (status == .authorized)
            }
        }
    }
    
    private func checkKeyboardEnabled() {
        // Check if our keyboard extension is in the list of enabled keyboards
        guard let keyboards = UserDefaults.standard.object(forKey: "AppleKeyboards") as? [String] else {
            isKeyboardEnabled = false
            return
        }
        
        // Look for our keyboard bundle identifier
        let keyboardBundleId = "com.voiceink.app.VoiceInkKeyboard"
        isKeyboardEnabled = keyboards.contains(keyboardBundleId)
    }
}