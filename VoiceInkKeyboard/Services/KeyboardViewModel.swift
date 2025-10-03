import Foundation
import UIKit
import AVFoundation
import Speech
import Combine

class KeyboardViewModel: ObservableObject {
    @Published var isRecording = false
    @Published var lastTranscription = ""
    @Published var hasRecentTranscription = false
    @Published var recordingDuration: TimeInterval = 0
    @Published var audioLevel: Float = 0
    @Published var canRecord = true
    @Published var hasTranscriptionHistory = false
    
    private weak var textDocumentProxy: UITextDocumentProxy?
    private var audioRecorder: AVAudioRecorder?
    private var recordingTimer: Timer?
    private var recordingStartTime: Date?
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    var formattedRecordingTime: String {
        let minutes = Int(recordingDuration) / 60
        let seconds = Int(recordingDuration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    init(textDocumentProxy: UITextDocumentProxy) {
        self.textDocumentProxy = textDocumentProxy
        setupAudioSession()
        checkPermissions()
        loadRecentTranscription()
    }
    
    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try audioSession.setActive(true)
        } catch {
            print("Failed to set up audio session: \(error)")
            canRecord = false
        }
    }
    
    private func checkPermissions() {
        // Check microphone permission
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                self?.canRecord = granted
            }
        }
        
        // Check speech recognition permission
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                self?.canRecord = self?.canRecord ?? false && status == .authorized
            }
        }
    }
    
    private func loadRecentTranscription() {
        guard let userDefaults = UserDefaults(suiteName: "group.com.voiceink.app") else { return }
        
        if let transcription = userDefaults.string(forKey: "lastTranscription"),
           let date = userDefaults.object(forKey: "lastTranscriptionDate") as? Date,
           Date().timeIntervalSince(date) < 300 { // Show if less than 5 minutes old
            lastTranscription = transcription
            hasRecentTranscription = true
        }
        
        // Check if there's any history
        if let history = userDefaults.array(forKey: "transcriptionHistory") as? [[String: Any]], !history.isEmpty {
            hasTranscriptionHistory = true
        }
    }
    
    func startRecording() {
        guard canRecord, !isRecording else { return }
        
        isRecording = true
        recordingStartTime = Date()
        recordingDuration = 0
        
        // Start recording timer
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let startTime = self.recordingStartTime else { return }
            self.recordingDuration = Date().timeIntervalSince(startTime)
        }
        
        // Start audio recording
        startAudioRecording()
    }
    
    func stopRecording() {
        guard isRecording else { return }
        
        isRecording = false
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        // Stop audio recording
        audioRecorder?.stop()
        audioEngine.stop()
        recognitionRequest?.endAudio()
        
        // Process the recording
        if let audioURL = audioRecorder?.url {
            transcribeAudio(from: audioURL)
        }
    }
    
    private func startAudioRecording() {
        // Set up audio file
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioFilename = documentsPath.appendingPathComponent("keyboard_recording.m4a")
        
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 16000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            
            // Start real-time transcription
            startRealtimeTranscription()
            
            // Update audio levels
            Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] timer in
                guard let self = self, self.isRecording else {
                    timer.invalidate()
                    return
                }
                
                self.audioRecorder?.updateMeters()
                let normalizedLevel = self.normalizeLevel(self.audioRecorder?.averagePower(forChannel: 0) ?? -160)
                self.audioLevel = normalizedLevel
            }
        } catch {
            print("Failed to start recording: \(error)")
            stopRecording()
        }
    }
    
    private func startRealtimeTranscription() {
        guard let recognizer = speechRecognizer, recognizer.isAvailable else { return }
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else { return }
        
        recognitionRequest.shouldReportPartialResults = true
        recognitionRequest.requiresOnDeviceRecognition = false
        
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
        }
        
        audioEngine.prepare()
        
        do {
            try audioEngine.start()
            
            recognitionTask = recognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
                guard let self = self else { return }
                
                if let result = result {
                    let transcription = result.bestTranscription.formattedString
                    DispatchQueue.main.async {
                        self.lastTranscription = transcription
                        self.hasRecentTranscription = true
                    }
                }
                
                if error != nil || result?.isFinal == true {
                    self.audioEngine.stop()
                    inputNode.removeTap(onBus: 0)
                    self.recognitionRequest = nil
                    self.recognitionTask = nil
                }
            }
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }
    
    private func transcribeAudio(from url: URL) {
        // For now, we rely on the real-time transcription
        // In a full implementation, we would also process the audio file with Whisper
        saveTranscriptionToHistory(lastTranscription)
    }
    
    private func saveTranscriptionToHistory(_ text: String) {
        guard !text.isEmpty else { return }
        guard let userDefaults = UserDefaults(suiteName: "group.com.voiceink.app") else { return }
        
        // Save last transcription
        userDefaults.set(text, forKey: "lastTranscription")
        userDefaults.set(Date(), forKey: "lastTranscriptionDate")
        
        // Update history
        var history = userDefaults.array(forKey: "transcriptionHistory") as? [[String: Any]] ?? []
        let entry: [String: Any] = [
            "text": text,
            "date": Date(),
            "duration": recordingDuration
        ]
        
        history.insert(entry, at: 0)
        
        // Keep only last 20 entries
        if history.count > 20 {
            history = Array(history.prefix(20))
        }
        
        userDefaults.set(history, forKey: "transcriptionHistory")
        userDefaults.synchronize()
        
        hasTranscriptionHistory = true
    }
    
    func insertTranscription() {
        textDocumentProxy?.insertText(lastTranscription)
        cancelTranscription()
    }
    
    func cancelTranscription() {
        lastTranscription = ""
        hasRecentTranscription = false
    }
    
    func insertText(_ text: String) {
        textDocumentProxy?.insertText(text)
    }
    
    func showTranscriptionHistory() {
        // This would show a view with recent transcriptions
        // For now, we'll just insert the most recent one
        if hasRecentTranscription {
            insertTranscription()
        }
    }
    
    private func normalizeLevel(_ level: Float) -> Float {
        let minDb: Float = -60
        let maxDb: Float = 0
        
        let clampedLevel = max(minDb, min(maxDb, level))
        return (clampedLevel - minDb) / (maxDb - minDb)
    }
}