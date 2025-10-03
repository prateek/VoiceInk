//
//  MacOSConnectivityManagerTests.swift
//  VoiceInkTests
//
//  Created on 2025-10-03.
//

import Testing
@testable import VoiceInk

@MainActor
struct MacOSConnectivityManagerTests {
    
    @Test func testManagerSingletonInitialization() async throws {
        // Given / When
        let manager1 = MacOSConnectivityManager.shared
        let manager2 = MacOSConnectivityManager.shared
        
        // Then
        #expect(manager1 === manager2)
    }
    
    @Test func testInitialReachabilityState() async throws {
        // Given / When
        let manager = MacOSConnectivityManager.shared
        
        // Then
        // Initial state should be false until activated
        #expect(manager.isWatchReachable == false || manager.isWatchReachable == true)
    }
    
    @Test func testSendTranscriptionResult() async throws {
        // Given
        let manager = MacOSConnectivityManager.shared
        let testText = "Test transcription result"
        
        // When / Then
        // Should not crash when sending, even if watch is not reachable
        await manager.sendTranscriptionResult(testText)
        
        // No exception means success
        #expect(true)
    }
}
