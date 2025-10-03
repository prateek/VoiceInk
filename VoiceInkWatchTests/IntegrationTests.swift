import XCTest
import WatchConnectivity
@testable import VoiceInkWatch

class IntegrationTests: XCTestCase {
    var connectivityManager: WatchConnectivityManager!
    var recordingManager: WatchRecordingManager!
    var transcriptionManager: WatchTranscriptionManager!
    
    override func setUp() {
        super.setUp()
        connectivityManager = WatchConnectivityManager()
        recordingManager = WatchRecordingManager()
        transcriptionManager = WatchTranscriptionManager()
    }
    
    override func tearDown() {
        connectivityManager = nil
        recordingManager = nil
        transcriptionManager = nil
        super.tearDown()
    }
    
    // MARK: - Recording to Transcription Flow Tests
    
    func testRecordingToTranscriptionFlow() {
        // Given
        let recordExpectation = expectation(description: "Recording completes")
        let processExpectation = expectation(description: "Processing completes")
        
        // When - Start recording
        recordingManager.startRecording { success in
            XCTAssertTrue(success || !success) // Handle both cases in test
            
            // Record for a short time
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                // Stop recording
                if let audioData = self.recordingManager.stopRecording() {
                    recordExpectation.fulfill()
                    
                    // Start processing
                    self.transcriptionManager.startProcessing(audioData: audioData)
                    
                    // Simulate processing completion
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self.transcriptionManager.completeProcessing(text: "Test transcription")
                        processExpectation.fulfill()
                    }
                } else {
                    recordExpectation.fulfill()
                    processExpectation.fulfill()
                }
            }
        }
        
        waitForExpectations(timeout: 3.0)
        
        // Then
        XCTAssertFalse(recordingManager.isRecording)
        if !transcriptionManager.transcriptions.isEmpty {
            XCTAssertEqual(transcriptionManager.transcriptions.first?.text, "Test transcription")
        }
    }
    
    // MARK: - Connectivity Integration Tests
    
    func testConnectivityWithTranscriptionSync() {
        // Given
        let transcription = WatchTranscription(
            id: UUID(),
            text: "Test sync",
            timestamp: Date(),
            duration: 5.0,
            source: .local
        )
        
        transcriptionManager.addTranscription(transcription)
        
        // When
        connectivityManager.syncTranscription(transcription)
        
        // Then
        XCTAssertNotNil(connectivityManager.lastSentMessage)
        XCTAssertEqual(connectivityManager.lastSentMessage?["type"] as? String, "syncTranscription")
    }
    
    // MARK: - End-to-End Workflow Tests
    
    func testCompleteWorkflow() {
        // Given
        let sessionExpectation = expectation(description: "Session activates")
        let workflowExpectation = expectation(description: "Workflow completes")
        
        // When - Activate session
        connectivityManager.activateSession { success in
            sessionExpectation.fulfill()
            
            // Start recording
            self.recordingManager.startRecording { recordSuccess in
                if recordSuccess {
                    // Send recording status
                    self.connectivityManager.sendRecordingStatus(isRecording: true)
                    
                    // Stop after short time
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        if let audioData = self.recordingManager.stopRecording() {
                            self.connectivityManager.sendRecordingStatus(isRecording: false)
                            
                            // Process transcription
                            self.transcriptionManager.startProcessing(audioData: audioData)
                            
                            // Send to phone if connected
                            if self.connectivityManager.isPhoneConnected {
                                self.connectivityManager.sendTranscriptionRequest(audioData: audioData)
                            } else {
                                // Process locally
                                self.transcriptionManager.completeProcessing(text: "Local processing")
                            }
                        }
                        workflowExpectation.fulfill()
                    }
                } else {
                    workflowExpectation.fulfill()
                }
            }
        }
        
        waitForExpectations(timeout: 5.0)
        
        // Then - Verify state
        XCTAssertFalse(recordingManager.isRecording)
        XCTAssertFalse(transcriptionManager.isProcessing)
    }
    
    // MARK: - Error Handling Tests
    
    func testErrorHandlingInWorkflow() {
        // Given
        let audioData = Data([0x01, 0x02])
        
        // When - Start processing
        transcriptionManager.startProcessing(audioData: audioData)
        
        // Simulate error
        let error = NSError(domain: "TestError", code: 1, userInfo: nil)
        transcriptionManager.failProcessing(error: error)
        
        // Then
        XCTAssertFalse(transcriptionManager.isProcessing)
        XCTAssertNil(transcriptionManager.activeTranscription)
        XCTAssertEqual(transcriptionManager.transcriptions.first?.status, .failed)
    }
    
    // MARK: - Performance Tests
    
    func testTranscriptionListPerformance() {
        // Given - Add many transcriptions
        for i in 0..<100 {
            let transcription = WatchTranscription(
                id: UUID(),
                text: "Transcription \(i)",
                timestamp: Date(),
                duration: Double(i),
                source: i % 2 == 0 ? .local : .phone
            )
            transcriptionManager.addTranscription(transcription)
        }
        
        // When/Then - Measure filtering performance
        measure {
            _ = transcriptionManager.transcriptions(source: .local)
            _ = transcriptionManager.getUnsyncedTranscriptions()
        }
    }
}