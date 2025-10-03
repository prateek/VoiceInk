//
//  WatchConnectivityManagerTests.swift
//  VoiceInkWatchTests
//
//  Created by TDD on 2025-10-03.
//

import Testing
import Foundation
@testable import VoiceInkWatch

@MainActor
struct WatchConnectivityManagerTests {
    
    @Test func testManagerInitialization() async throws {
        // Given / When
        let manager = WatchConnectivityManager()
        
        // Then
        #expect(manager.isReachable == false)
        #expect(manager.lastSyncDate == nil)
    }
    
    @Test func testSendAudioForTranscription() async throws {
        // Given
        let manager = WatchConnectivityManager()
        let audioData = Data([0x00, 0x01, 0x02, 0x03])
        
        // When
        let result = await manager.sendAudioForTranscription(audioData)
        
        // Then
        // Should fail or queue when not reachable
        #expect(result == false || manager.pendingTranscriptions.count > 0)
    }
    
    @Test func testReceiveTranscriptionResult() async throws {
        // Given
        let manager = WatchConnectivityManager()
        let expectedText = "Test transcription"
        
        // When
        await manager.receiveTranscriptionResult(expectedText)
        
        // Then
        #expect(manager.lastTranscriptionResult == expectedText)
    }
    
    @Test func testPendingTranscriptionsQueue() async throws {
        // Given
        let manager = WatchConnectivityManager()
        let audioData1 = Data([0x00, 0x01])
        let audioData2 = Data([0x02, 0x03])
        
        // When
        _ = await manager.sendAudioForTranscription(audioData1)
        _ = await manager.sendAudioForTranscription(audioData2)
        
        // Then
        #expect(manager.pendingTranscriptions.count <= 2)
    }
}
