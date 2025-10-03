import Foundation
import SwiftData

@MainActor
class SettingsManager: ObservableObject {
    @Published var transcriptionLanguage: String {
        didSet {
            UserDefaults.standard.set(transcriptionLanguage, forKey: "transcriptionLanguage")
        }
    }
    
    @Published var modelSize: String {
        didSet {
            UserDefaults.standard.set(modelSize, forKey: "modelSize")
        }
    }
    
    @Published var enableHapticFeedback: Bool {
        didSet {
            UserDefaults.standard.set(enableHapticFeedback, forKey: "enableHapticFeedback")
        }
    }
    
    init() {
        self.transcriptionLanguage = UserDefaults.standard.string(forKey: "transcriptionLanguage") ?? "en"
        self.modelSize = UserDefaults.standard.string(forKey: "modelSize") ?? "base"
        self.enableHapticFeedback = UserDefaults.standard.bool(forKey: "enableHapticFeedback")
    }
    
    func clearAllData() {
        // Clear UserDefaults
        if let bundleID = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundleID)
        }
        
        // Clear app group data
        if let userDefaults = UserDefaults(suiteName: "group.com.voiceink.app") {
            userDefaults.removePersistentDomain(forName: "group.com.voiceink.app")
        }
        
        // Reset to defaults
        transcriptionLanguage = "en"
        modelSize = "base"
        enableHapticFeedback = true
    }
}