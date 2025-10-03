import Foundation
import Combine

@MainActor
class KeyboardDataManager: ObservableObject {
    @Published var lastKeyboardTranscription: String?
    @Published var keyboardTranscriptionHistory: [(text: String, date: Date)] = []
    
    private var cancellables = Set<AnyCancellable>()
    private let userDefaults = UserDefaults(suiteName: "group.com.voiceink.app")
    
    init() {
        loadKeyboardData()
    }
    
    func startMonitoring() {
        // Monitor for changes from the keyboard extension
        Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.checkForNewTranscriptions()
            }
            .store(in: &cancellables)
    }
    
    private func loadKeyboardData() {
        guard let userDefaults = userDefaults else { return }
        
        // Load last transcription
        if let text = userDefaults.string(forKey: "lastTranscription"),
           let date = userDefaults.object(forKey: "lastTranscriptionDate") as? Date {
            lastKeyboardTranscription = text
        }
        
        // Load history
        if let historyData = userDefaults.array(forKey: "transcriptionHistory") as? [[String: Any]] {
            keyboardTranscriptionHistory = historyData.compactMap { dict in
                guard let text = dict["text"] as? String,
                      let date = dict["date"] as? Date else { return nil }
                return (text, date)
            }
        }
    }
    
    private func checkForNewTranscriptions() {
        loadKeyboardData()
    }
    
    func clearKeyboardData() {
        guard let userDefaults = userDefaults else { return }
        
        userDefaults.removeObject(forKey: "lastTranscription")
        userDefaults.removeObject(forKey: "lastTranscriptionDate")
        userDefaults.removeObject(forKey: "transcriptionHistory")
        userDefaults.synchronize()
        
        lastKeyboardTranscription = nil
        keyboardTranscriptionHistory = []
    }
}