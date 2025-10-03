//
//  WatchConnectivityManager.swift
//  VoiceInkWatch
//
//  Created on 2025-10-03.
//

import Foundation
import WatchConnectivity
import Observation

@MainActor
@Observable
class WatchConnectivityManager: NSObject {
    private(set) var isReachable = false
    private(set) var lastSyncDate: Date?
    private(set) var lastTranscriptionResult: String?
    private(set) var pendingTranscriptions: [Data] = []
    
    private var session: WCSession?
    
    override init() {
        super.init()
        setupWatchConnectivity()
    }
    
    private func setupWatchConnectivity() {
        guard WCSession.isSupported() else { return }
        
        session = WCSession.default
        session?.delegate = self
        session?.activate()
    }
    
    func sendAudioForTranscription(_ audioData: Data) async -> Bool {
        guard let session = session, session.isReachable else {
            // Queue for later if not reachable
            pendingTranscriptions.append(audioData)
            return false
        }
        
        let message: [String: Any] = [
            "type": "audioTranscription",
            "audioData": audioData,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        do {
            try await session.sendMessage(message) { _ in }
            return true
        } catch {
            pendingTranscriptions.append(audioData)
            return false
        }
    }
    
    func receiveTranscriptionResult(_ text: String) async {
        lastTranscriptionResult = text
        lastSyncDate = Date()
    }
    
    private func processPendingTranscriptions() async {
        guard let session = session, session.isReachable, !pendingTranscriptions.isEmpty else {
            return
        }
        
        let pending = pendingTranscriptions
        pendingTranscriptions.removeAll()
        
        for audioData in pending {
            _ = await sendAudioForTranscription(audioData)
        }
    }
}

extension WatchConnectivityManager: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in
            isReachable = session.isReachable
            if activationState == .activated && session.isReachable {
                await processPendingTranscriptions()
            }
        }
    }
    
    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in
            isReachable = session.isReachable
            if session.isReachable {
                await processPendingTranscriptions()
            }
        }
    }
    
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        Task { @MainActor in
            if let type = message["type"] as? String, type == "transcriptionResult",
               let text = message["text"] as? String {
                await receiveTranscriptionResult(text)
            }
        }
    }
}
