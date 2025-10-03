import Foundation
import SwiftData
import AVFoundation
import Speech
import Combine

@MainActor
class WhisperStateiOS: ObservableObject {
    @Published var isRecording = false
    @Published var isTranscribing = false
    @Published var currentTranscription = ""
    @Published var lastTranscription: TranscriptioniOS?
    @Published var audioLevel: Float = 0.0
    @Published var recordingDuration: TimeInterval = 0
    @Published var isModelLoaded = false
    @Published var error: Error?
    
    private var audioRecorder: AVAudioRecorder?
    private var audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    
    private var recordingTimer: Timer?
    private var recordingStartTime: Date?
    private let modelContext: ModelContext
    
    private var whisperModel: WhisperModel?
    private let audioProcessor = AudioProcessor()
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        setupAudioSession()
        loadWhisperModel()
    }
    
    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try audioSession.setActive(true)
        } catch {
            print("Failed to set up audio session: \(error)")
        }
    }
    
    private func loadWhisperModel() {
        Task {
            do {
                // Load the whisper model for iOS
                whisperModel = try await WhisperModel.loadModel()
                isModelLoaded = true
            } catch {
                self.error = error
                print("Failed to load Whisper model: \(error)")
            }
        }
    }
    
    func startRecording() {
        guard !isRecording else { return }
        
        isRecording = true
        recordingStartTime = Date()
        currentTranscription = ""
        
        // Start recording timer
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            Task { @MainActor in
                if let startTime = self.recordingStartTime {
                    self.recordingDuration = Date().timeIntervalSince(startTime)
                }
            }
        }
        
        // Configure and start audio recording
        startAudioRecording()
    }
    
    func stopRecording() {
        guard isRecording else { return }
        
        isRecording = false
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        // Stop audio recording and process
        stopAudioRecording()
    }
    
    private func startAudioRecording() {
        let audioFilename = getDocumentsDirectory().appendingPathComponent("recording.m4a")
        
        let settings = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 16000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            
            // Update audio levels
            Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
                guard self.isRecording else {
                    timer.invalidate()
                    return
                }
                
                self.audioRecorder?.updateMeters()
                let normalizedLevel = self.normalizeLevel(self.audioRecorder?.averagePower(forChannel: 0) ?? -160)
                
                Task { @MainActor in
                    self.audioLevel = normalizedLevel
                }
            }
        } catch {
            self.error = error
            print("Failed to start recording: \(error)")
        }
    }
    
    private func stopAudioRecording() {
        audioRecorder?.stop()
        
        guard let audioURL = audioRecorder?.url else { return }
        
        // Process the audio file
        Task {
            await transcribeAudio(from: audioURL)
        }
    }
    
    private func transcribeAudio(from url: URL) async {
        isTranscribing = true
        
        do {
            // Use whisper model to transcribe
            if let whisperModel = whisperModel {
                let transcription = try await whisperModel.transcribe(audioURL: url)
                
                // Save transcription
                let transcriptionRecord = TranscriptioniOS(
                    text: transcription,
                    date: Date(),
                    duration: recordingDuration
                )
                
                modelContext.insert(transcriptionRecord)
                try modelContext.save()
                
                await MainActor.run {
                    self.currentTranscription = transcription
                    self.lastTranscription = transcriptionRecord
                    self.isTranscribing = false
                }
                
                // Share with keyboard extension via app group
                shareTranscriptionWithKeyboard(transcription)
            }
        } catch {
            await MainActor.run {
                self.error = error
                self.isTranscribing = false
            }
        }
    }
    
    private func shareTranscriptionWithKeyboard(_ text: String) {
        guard let userDefaults = UserDefaults(suiteName: "group.com.voiceink.app") else { return }
        
        userDefaults.set(text, forKey: "lastTranscription")
        userDefaults.set(Date(), forKey: "lastTranscriptionDate")
        userDefaults.synchronize()
    }
    
    private func normalizeLevel(_ level: Float) -> Float {
        let minDb: Float = -60
        let maxDb: Float = 0
        
        let clampedLevel = max(minDb, min(maxDb, level))
        return (clampedLevel - minDb) / (maxDb - minDb)
    }
    
    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}

// Placeholder for WhisperModel - to be implemented with actual whisper.cpp integration
class WhisperModel {
    static func loadModel() async throws -> WhisperModel {
        // TODO: Implement actual model loading
        return WhisperModel()
    }
    
    func transcribe(audioURL: URL) async throws -> String {
        // TODO: Implement actual transcription using whisper.cpp
        // For now, return a placeholder
        return "Transcribed text from audio"
    }
}