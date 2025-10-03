//
//  WatchTranscriptionModelTests.swift
//  VoiceInkWatchTests
//
//  Created by TDD on 2025-10-03.
//

import Testing
import Foundation
@testable import VoiceInkWatch

struct WatchTranscriptionModelTests {
    
    @Test func testTranscriptionModelInitialization() async throws {
        // Given
        let text = "Hello World"
        let duration = 5.0
        
        // When
        let transcription = WatchTranscription(text: text, duration: duration)
        
        // Then
        #expect(transcription.text == text)
        #expect(transcription.duration == duration)
        #expect(transcription.id != UUID(uuidString: "00000000-0000-0000-0000-000000000000"))
        #expect(transcription.timestamp != nil)
    }
    
    @Test func testTranscriptionStatusDefault() async throws {
        // Given
        let transcription = WatchTranscription(text: "Test", duration: 1.0)
        
        // Then
        #expect(transcription.status == .pending)
    }
    
    @Test func testTranscriptionStatusUpdate() async throws {
        // Given
        var transcription = WatchTranscription(text: "Test", duration: 1.0)
        
        // When
        transcription.status = .completed
        
        // Then
        #expect(transcription.status == .completed)
    }
    
    @Test func testTranscriptionCodable() async throws {
        // Given
        let original = WatchTranscription(text: "Test transcription", duration: 3.5)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(original)
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(WatchTranscription.self, from: data)
        
        // Then
        #expect(decoded.text == original.text)
        #expect(decoded.duration == original.duration)
        #expect(decoded.id == original.id)
    }
}
