import Foundation
import WatchConnectivity
import Combine

class WatchConnectivityManager: NSObject, ObservableObject {
    @Published var isReachable: Bool = false
    @Published var isPhoneConnected: Bool = false
    @Published var lastReceivedTranscription: WatchTranscription?
    @Published var transcriptions: [WatchTranscription] = []
    
    // For testing
    var lastSentMessage: [String: Any]?
    
    private let session: WCSession
    private var cancellables = Set<AnyCancellable>()
    
    override init() {
        self.session = WCSession.default
        super.init()
        
        if WCSession.isSupported() {
            session.delegate = self
        }
    }
    
    func activateSession(completion: @escaping (Bool) -> Void) {
        guard WCSession.isSupported() else {
            completion(false)
            return
        }
        
        if session.activationState == .activated {
            completion(true)
            return
        }
        
        // Store completion handler for when activation completes
        activationCompletion = completion
        session.activate()
    }
    
    private var activationCompletion: ((Bool) -> Void)?
    
    // MARK: - Sending Messages
    
    func sendRecordingStatus(isRecording: Bool) {
        let message: [String: Any] = [
            "type": "recordingStatus",
            "isRecording": isRecording,
            "timestamp": Date()
        ]
        
        sendMessage(message)
    }
    
    func sendTranscriptionRequest(audioData: Data) {
        let message: [String: Any] = [
            "requestType": "transcribe",
            "audioData": audioData,
            "timestamp": Date()
        ]
        
        sendMessage(message)
    }
    
    func syncTranscription(_ transcription: WatchTranscription) {
        let message: [String: Any] = [
            "type": "syncTranscription",
            "transcription": transcription.toDictionary(),
            "timestamp": Date()
        ]
        
        sendMessage(message)
    }
    
    private func sendMessage(_ message: [String: Any]) {
        lastSentMessage = message
        
        guard session.isReachable else {
            print("Phone is not reachable")
            return
        }
        
        session.sendMessage(message, replyHandler: nil) { error in
            print("Error sending message: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Receiving Messages
    
    private func handleReceivedMessage(_ message: [String: Any]) {
        guard let type = message["type"] as? String else { return }
        
        switch type {
        case "transcription":
            handleTranscriptionMessage(message)
        case "connectionStatus":
            handleConnectionStatus(message)
        case "syncedTranscriptions":
            handleSyncedTranscriptions(message)
        default:
            print("Unknown message type: \(type)")
        }
    }
    
    private func handleTranscriptionMessage(_ message: [String: Any]) {
        guard let text = message["text"] as? String,
              let timestamp = message["timestamp"] as? Date else { return }
        
        let transcription = WatchTranscription(
            id: UUID(),
            text: text,
            timestamp: timestamp,
            duration: message["duration"] as? TimeInterval ?? 0,
            source: .phone
        )
        
        DispatchQueue.main.async {
            self.lastReceivedTranscription = transcription
            self.transcriptions.append(transcription)
        }
    }
    
    private func handleConnectionStatus(_ message: [String: Any]) {
        guard let isConnected = message["isConnected"] as? Bool else { return }
        
        DispatchQueue.main.async {
            self.isPhoneConnected = isConnected
        }
    }
    
    private func handleSyncedTranscriptions(_ message: [String: Any]) {
        guard let transcriptionsData = message["transcriptions"] as? [[String: Any]] else { return }
        
        let transcriptions = transcriptionsData.compactMap { WatchTranscription.fromDictionary($0) }
        
        DispatchQueue.main.async {
            self.transcriptions.append(contentsOf: transcriptions)
        }
    }
}

// MARK: - WCSessionDelegate

extension WatchConnectivityManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("Session activation failed: \(error.localizedDescription)")
            activationCompletion?(false)
        } else {
            print("Session activated with state: \(activationState.rawValue)")
            DispatchQueue.main.async {
                self.isReachable = session.isReachable
            }
            activationCompletion?(true)
        }
        activationCompletion = nil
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
            self.isReachable = session.isReachable
        }
    }
}

// MARK: - WatchTranscription Extensions

extension WatchTranscription {
    func toDictionary() -> [String: Any] {
        return [
            "id": id.uuidString,
            "text": text,
            "timestamp": timestamp,
            "duration": duration,
            "source": source.rawValue,
            "status": status.rawValue,
            "isSynced": isSynced
        ]
    }
    
    static func fromDictionary(_ dict: [String: Any]) -> WatchTranscription? {
        guard let idString = dict["id"] as? String,
              let id = UUID(uuidString: idString),
              let text = dict["text"] as? String,
              let timestamp = dict["timestamp"] as? Date,
              let duration = dict["duration"] as? TimeInterval,
              let sourceString = dict["source"] as? String,
              let source = TranscriptionSource(rawValue: sourceString) else {
            return nil
        }
        
        var transcription = WatchTranscription(
            id: id,
            text: text,
            timestamp: timestamp,
            duration: duration,
            source: source
        )
        
        if let statusString = dict["status"] as? String,
           let status = TranscriptionStatus(rawValue: statusString) {
            transcription.status = status
        }
        
        if let isSynced = dict["isSynced"] as? Bool {
            transcription.isSynced = isSynced
        }
        
        return transcription
    }
}