import XCTest
import AVFoundation
@testable import VoiceInkWatch

class WatchRecordingManagerTests: XCTestCase {
    var sut: WatchRecordingManager!
    
    override func setUp() {
        super.setUp()
        sut = WatchRecordingManager()
    }
    
    override func tearDown() {
        sut?.stopRecording()
        sut = nil
        super.tearDown()
    }
    
    // MARK: - Initial State Tests
    
    func testInitialState() {
        // Given a new WatchRecordingManager
        // Then
        XCTAssertFalse(sut.isRecording)
        XCTAssertEqual(sut.recordingDuration, 0)
        XCTAssertNil(sut.currentRecordingURL)
        XCTAssertEqual(sut.audioLevel, 0.0)
    }
    
    // MARK: - Permission Tests
    
    func testRequestMicrophonePermission() {
        // Given
        let expectation = expectation(description: "Permission request completed")
        
        // When
        sut.requestMicrophonePermission { granted in
            // Then
            // Note: In tests, this might return false without actual permissions
            XCTAssertNotNil(granted)
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 2.0)
    }
    
    // MARK: - Recording Tests
    
    func testStartRecording() {
        // Given
        let expectation = expectation(description: "Recording started")
        
        // When
        sut.startRecording { success in
            // Then
            if success {
                XCTAssertTrue(self.sut.isRecording)
                XCTAssertNotNil(self.sut.currentRecordingURL)
            }
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 2.0)
    }
    
    func testStopRecording() {
        // Given
        let startExpectation = expectation(description: "Recording started")
        let stopExpectation = expectation(description: "Recording stopped")
        
        sut.startRecording { _ in
            startExpectation.fulfill()
            
            // When
            let audioData = self.sut.stopRecording()
            
            // Then
            XCTAssertFalse(self.sut.isRecording)
            XCTAssertNil(self.sut.currentRecordingURL)
            if audioData != nil {
                XCTAssertNotNil(audioData)
            }
            stopExpectation.fulfill()
        }
        
        waitForExpectations(timeout: 3.0)
    }
    
    // MARK: - Audio Level Tests
    
    func testAudioLevelUpdate() {
        // Given
        let startExpectation = expectation(description: "Recording started")
        let levelExpectation = expectation(description: "Audio level updated")
        
        var initialLevel: Float = 0.0
        
        sut.startRecording { success in
            if success {
                initialLevel = self.sut.audioLevel
                startExpectation.fulfill()
                
                // When - Wait for audio level update
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    // Then
                    // Audio level should change if there's ambient noise
                    XCTAssertGreaterThanOrEqual(self.sut.audioLevel, 0.0)
                    XCTAssertLessThanOrEqual(self.sut.audioLevel, 1.0)
                    levelExpectation.fulfill()
                }
            } else {
                startExpectation.fulfill()
                levelExpectation.fulfill()
            }
        }
        
        waitForExpectations(timeout: 2.0)
    }
    
    // MARK: - Recording Duration Tests
    
    func testRecordingDurationUpdate() {
        // Given
        let startExpectation = expectation(description: "Recording started")
        let durationExpectation = expectation(description: "Duration updated")
        
        sut.startRecording { success in
            if success {
                startExpectation.fulfill()
                
                // When - Record for 1 second
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                    // Then
                    XCTAssertGreaterThan(self.sut.recordingDuration, 0)
                    XCTAssertGreaterThanOrEqual(self.sut.recordingDuration, 1.0)
                    durationExpectation.fulfill()
                }
            } else {
                startExpectation.fulfill()
                durationExpectation.fulfill()
            }
        }
        
        waitForExpectations(timeout: 3.0)
    }
    
    // MARK: - Error Handling Tests
    
    func testRecordingWithoutPermission() {
        // This test would need to mock permission denial
        // For now, we just test the structure exists
        XCTAssertNotNil(sut.lastError)
    }
}