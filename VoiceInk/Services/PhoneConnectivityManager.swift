import Foundation
import WatchConnectivity
import Combine
import SwiftData

class PhoneConnectivityManager: NSObject, ObservableObject {
    @Published var isWatchAppInstalled: Bool = false
    @Published var isWatchReachable: Bool = false
    @Published var lastReceivedAudioData: Data?
    @Published var watchRecordingStatus: Bool = false
    
    private let session: WCSession
    private let whisperState: WhisperState
    private let modelContext: ModelContext
    private var cancellables = Set<AnyCancellable>()
    
    init(whisperState: WhisperState, modelContext: ModelContext) {
        self.whisperState = whisperState
        self.modelContext = modelContext
        self.session = WCSession.default
        super.init()
        
        if WCSession.isSupported() {
            session.delegate = self
            session.activate()
        }
        
        // Observe WhisperState transcription updates
        whisperState.$transcriptionText
            .sink { [weak self] text in
                if let text = text, !text.isEmpty {
                    self?.sendTranscriptionToWatch(text: text)
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Sending Messages to Watch
    
    func sendTranscriptionToWatch(text: String) {
        guard session.isReachable else { return }
        
        let message: [String: Any] = [
            "type": "transcription",
            "text": text,
            "timestamp": Date(),
            "duration": whisperState.lastRecordingDuration ?? 0
        ]
        
        session.sendMessage(message, replyHandler: nil) { error in
            print("Error sending transcription to watch: \(error.localizedDescription)")
        }
    }
    
    func sendConnectionStatus(isConnected: Bool) {
        guard session.isReachable else { return }
        
        let message: [String: Any] = [
            "type": "connectionStatus",
            "isConnected": isConnected
        ]
        
        session.sendMessage(message, replyHandler: nil, errorHandler: nil)
    }
    
    func syncTranscriptions() {
        guard session.isReachable else { return }
        
        // Fetch recent transcriptions from SwiftData
        let fetchDescriptor = FetchDescriptor<Transcription>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        
        do {
            let transcriptions = try modelContext.fetch(fetchDescriptor)
            let limitedTranscriptions = Array(transcriptions.prefix(20)) // Send only recent 20
            
            let transcriptionData = limitedTranscriptions.map { transcription in
                return [
                    "id": transcription.id.uuidString,
                    "text": transcription.text,
                    "timestamp": transcription.timestamp,
                    "duration": transcription.recordingDuration ?? 0
                ]
            }
            
            let message: [String: Any] = [
                "type": "syncedTranscriptions",
                "transcriptions": transcriptionData
            ]
            
            session.sendMessage(message, replyHandler: nil, errorHandler: nil)
        } catch {
            print("Error fetching transcriptions: \(error)")
        }
    }
    
    // MARK: - Receiving Messages from Watch
    
    private func handleReceivedMessage(_ message: [String: Any]) {
        guard let type = message["type"] as? String else {
            if let requestType = message["requestType"] as? String {
                handleRequestMessage(message, requestType: requestType)
            }
            return
        }
        
        switch type {
        case "recordingStatus":
            handleRecordingStatus(message)
        case "syncTranscription":
            handleSyncTranscription(message)
        default:
            print("Unknown message type: \(type)")
        }
    }
    
    private func handleRequestMessage(_ message: [String: Any], requestType: String) {
        switch requestType {
        case "transcribe":
            if let audioData = message["audioData"] as? Data {
                handleTranscriptionRequest(audioData: audioData)
            }
        default:
            print("Unknown request type: \(requestType)")
        }
    }
    
    private func handleRecordingStatus(_ message: [String: Any]) {
        guard let isRecording = message["isRecording"] as? Bool else { return }
        
        DispatchQueue.main.async {
            self.watchRecordingStatus = isRecording
        }
    }
    
    private func handleTranscriptionRequest(audioData: Data) {
        DispatchQueue.main.async { [weak self] in
            self?.lastReceivedAudioData = audioData
            
            // Create a temporary file for the audio data
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("watch_audio_\(Date().timeIntervalSince1970).m4a")
            
            do {
                try audioData.write(to: tempURL)
                
                // Use WhisperState to transcribe
                Task { @MainActor in
                    await self?.whisperState.transcribeAudioFile(at: tempURL)
                    
                    // Clean up temp file
                    try? FileManager.default.removeItem(at: tempURL)
                }
            } catch {
                print("Error writing audio data: \(error)")
            }
        }
    }
    
    private func handleSyncTranscription(_ message: [String: Any]) {
        guard let transcriptionDict = message["transcription"] as? [String: Any],
              let text = transcriptionDict["text"] as? String,
              let timestamp = transcriptionDict["timestamp"] as? Date else { return }
        
        // Save to SwiftData
        let transcription = Transcription(
            text: text,
            timestamp: timestamp,
            source: "Apple Watch"
        )
        
        if let duration = transcriptionDict["duration"] as? TimeInterval {
            transcription.recordingDuration = duration
        }
        
        modelContext.insert(transcription)
        
        do {
            try modelContext.save()
        } catch {
            print("Error saving watch transcription: \(error)")
        }
    }
}

// MARK: - WCSessionDelegate

extension PhoneConnectivityManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("Session activation failed: \(error.localizedDescription)")
        } else {
            DispatchQueue.main.async {
                self.isWatchAppInstalled = session.isWatchAppInstalled
                self.isWatchReachable = session.isReachable
            }
        }
    }
    
    func sessionDidBecomeInactive(_ session: WCSession) {
        // Required for iOS
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        // Required for iOS
        session.activate()
    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        handleReceivedMessage(message)
    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        handleReceivedMessage(message)
        replyHandler(["status": "received"])
    }
    
    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isWatchReachable = session.isReachable
        }
    }
}