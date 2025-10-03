//
//  WatchTranscription.swift
//  VoiceInkWatch
//
//  Created on 2025-10-03.
//

import Foundation

enum WatchTranscriptionStatus: String, Codable {
    case pending
    case completed
    case failed
}

struct WatchTranscription: Codable, Identifiable {
    let id: UUID
    var text: String
    var timestamp: Date
    var duration: TimeInterval
    var status: WatchTranscriptionStatus
    
    init(text: String, duration: TimeInterval, status: WatchTranscriptionStatus = .pending) {
        self.id = UUID()
        self.text = text
        self.timestamp = Date()
        self.duration = duration
        self.status = status
    }
}
