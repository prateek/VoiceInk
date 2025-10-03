import Foundation
import AVFoundation
import Combine

class WatchRecordingManager: NSObject, ObservableObject {
    @Published var isRecording: Bool = false
    @Published var recordingDuration: TimeInterval = 0
    @Published var audioLevel: Float = 0.0
    @Published var lastError: Error?
    
    var currentRecordingURL: URL?
    
    private var audioRecorder: AVAudioRecorder?
    private var recordingTimer: Timer?
    private var levelTimer: Timer?
    private var recordingStartTime: Date?
    
    override init() {
        super.init()
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        
        do {
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try audioSession.setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
            lastError = error
        }
    }
    
    // MARK: - Permissions
    
    func requestMicrophonePermission(completion: @escaping (Bool) -> Void) {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
    
    // MARK: - Recording Control
    
    func startRecording(completion: @escaping (Bool) -> Void) {
        // Check permission first
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            guard granted else {
                DispatchQueue.main.async {
                    self?.lastError = RecordingError.microphonePermissionDenied
                    completion(false)
                }
                return
            }
            
            DispatchQueue.main.async {
                self?.performStartRecording(completion: completion)
            }
        }
    }
    
    private func performStartRecording(completion: @escaping (Bool) -> Void) {
        // Create recording URL
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let recordingName = "recording_\(Date().timeIntervalSince1970).m4a"
        currentRecordingURL = documentsPath.appendingPathComponent(recordingName)
        
        guard let recordingURL = currentRecordingURL else {
            lastError = RecordingError.invalidURL
            completion(false)
            return
        }
        
        // Configure recorder settings
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: recordingURL, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.prepareToRecord()
            
            if audioRecorder?.record() == true {
                isRecording = true
                recordingStartTime = Date()
                startTimers()
                completion(true)
            } else {
                lastError = RecordingError.recordingFailed
                completion(false)
            }
        } catch {
            lastError = error
            completion(false)
        }
    }
    
    func stopRecording() -> Data? {
        guard isRecording else { return nil }
        
        audioRecorder?.stop()
        stopTimers()
        
        isRecording = false
        recordingDuration = 0
        audioLevel = 0.0
        
        // Read the recorded audio data
        if let url = currentRecordingURL {
            defer {
                // Clean up the file
                try? FileManager.default.removeItem(at: url)
                currentRecordingURL = nil
            }
            
            return try? Data(contentsOf: url)
        }
        
        currentRecordingURL = nil
        return nil
    }
    
    // MARK: - Timers
    
    private func startTimers() {
        // Duration timer
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let startTime = self.recordingStartTime else { return }
            self.recordingDuration = Date().timeIntervalSince(startTime)
        }
        
        // Level meter timer
        levelTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.updateAudioLevel()
        }
    }
    
    private func stopTimers() {
        recordingTimer?.invalidate()
        recordingTimer = nil
        levelTimer?.invalidate()
        levelTimer = nil
        recordingStartTime = nil
    }
    
    private func updateAudioLevel() {
        guard let recorder = audioRecorder, recorder.isRecording else { return }
        
        recorder.updateMeters()
        let level = recorder.averagePower(forChannel: 0)
        
        // Convert from dB to linear scale (0.0 to 1.0)
        let minDb: Float = -60.0
        let normalizedLevel = (level - minDb) / -minDb
        audioLevel = max(0.0, min(1.0, normalizedLevel))
    }
}

// MARK: - AVAudioRecorderDelegate

extension WatchRecordingManager: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            lastError = RecordingError.recordingFailed
        }
    }
    
    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        if let error = error {
            lastError = error
        }
    }
}

// MARK: - Recording Errors

enum RecordingError: LocalizedError {
    case microphonePermissionDenied
    case invalidURL
    case recordingFailed
    
    var errorDescription: String? {
        switch self {
        case .microphonePermissionDenied:
            return "Microphone permission denied"
        case .invalidURL:
            return "Invalid recording URL"
        case .recordingFailed:
            return "Recording failed"
        }
    }
}