//
//  WatchRecorderViewModelTests.swift
//  VoiceInkWatchTests
//
//  Created by TDD on 2025-10-03.
//

import Testing
import Foundation
@testable import VoiceInkWatch

@MainActor
struct WatchRecorderViewModelTests {
    
    @Test func testInitialState() async throws {
        // Given / When
        let viewModel = WatchRecorderViewModel()
        
        // Then
        #expect(viewModel.isRecording == false)
        #expect(viewModel.recordingDuration == 0.0)
        #expect(viewModel.transcriptionText == nil)
        #expect(viewModel.errorMessage == nil)
    }
    
    @Test func testStartRecording() async throws {
        // Given
        let viewModel = WatchRecorderViewModel()
        
        // When
        await viewModel.startRecording()
        
        // Then
        #expect(viewModel.isRecording == true)
        #expect(viewModel.errorMessage == nil)
    }
    
    @Test func testStopRecording() async throws {
        // Given
        let viewModel = WatchRecorderViewModel()
        await viewModel.startRecording()
        
        // When
        await viewModel.stopRecording()
        
        // Then
        #expect(viewModel.isRecording == false)
    }
    
    @Test func testRecordingDurationIncreases() async throws {
        // Given
        let viewModel = WatchRecorderViewModel()
        await viewModel.startRecording()
        
        // When
        try await Task.sleep(for: .milliseconds(100))
        
        // Then
        #expect(viewModel.recordingDuration > 0.0)
        
        // Cleanup
        await viewModel.stopRecording()
    }
    
    @Test func testCannotStartRecordingTwice() async throws {
        // Given
        let viewModel = WatchRecorderViewModel()
        await viewModel.startRecording()
        
        // When
        await viewModel.startRecording()
        
        // Then
        #expect(viewModel.isRecording == true)
        #expect(viewModel.errorMessage == nil)
        
        // Cleanup
        await viewModel.stopRecording()
    }
}
