//
//  MacOSConnectivityManager.swift
//  VoiceInk
//
//  Created on 2025-10-03.
//

import Foundation
import WatchConnectivity

@MainActor
class MacOSConnectivityManager: NSObject, ObservableObject {
    static let shared = MacOSConnectivityManager()
    
    @Published var isWatchReachable = false
    private var session: WCSession?
    private weak var whisperState: WhisperState?
    
    private override init() {
        super.init()
        setupWatchConnectivity()
    }
    
    func configure(with whisperState: WhisperState) {
        self.whisperState = whisperState
    }
    
    private func setupWatchConnectivity() {
        guard WCSession.isSupported() else { return }
        
        session = WCSession.default
        session?.delegate = self
        session?.activate()
    }
    
    func sendTranscriptionResult(_ text: String) async {
        guard let session = session, session.isReachable else { return }
        
        let message: [String: Any] = [
            "type": "transcriptionResult",
            "text": text,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        session.sendMessage(message, replyHandler: nil) { error in
            print("Error sending transcription result: \(error.localizedDescription)")
        }
    }
    
    private func handleAudioTranscription(_ audioData: Data) async {
        // Save audio data to temporary file
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("watch_audio_\(UUID().uuidString).wav")
        
        do {
            try audioData.write(to: tempURL)
            
            // Trigger transcription using WhisperState
            if let whisperState = whisperState {
                await whisperState.transcribeAudio(path: tempURL.path)
                
                // Send result back to watch
                if let transcription = whisperState.messageLog.last {
                    await sendTranscriptionResult(transcription)
                }
            }
            
            // Clean up temporary file
            try? FileManager.default.removeItem(at: tempURL)
        } catch {
            print("Error handling audio transcription: \(error.localizedDescription)")
        }
    }
}

extension MacOSConnectivityManager: WCSessionDelegate {
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {
        Task { @MainActor in
            isWatchReachable = false
        }
    }
    
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        Task { @MainActor in
            isWatchReachable = false
        }
    }
    
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in
            isWatchReachable = session.isReachable
        }
    }
    
    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in
            isWatchReachable = session.isReachable
        }
    }
    
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        Task { @MainActor in
            if let type = message["type"] as? String, type == "audioTranscription",
               let audioData = message["audioData"] as? Data {
                await handleAudioTranscription(audioData)
                replyHandler(["status": "received"])
            }
        }
    }
}
