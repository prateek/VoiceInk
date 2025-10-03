import XCTest
import WatchConnectivity
@testable import VoiceInkWatch

class WatchConnectivityManagerTests: XCTestCase {
    var sut: WatchConnectivityManager!
    
    override func setUp() {
        super.setUp()
        sut = WatchConnectivityManager()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    // MARK: - Initial State Tests
    
    func testInitialState() {
        // Given a new WatchConnectivityManager
        // Then
        XCTAssertFalse(sut.isReachable)
        XCTAssertNil(sut.lastReceivedTranscription)
        XCTAssertTrue(sut.transcriptions.isEmpty)
    }
    
    // MARK: - Session Activation Tests
    
    func testSessionActivation() {
        // Given
        let expectation = expectation(description: "Session should activate")
        
        // When
        sut.activateSession { success in
            // Then
            XCTAssertTrue(success)
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 5.0)
    }
    
    // MARK: - Message Sending Tests
    
    func testSendRecordingStatus() {
        // Given
        let isRecording = true
        
        // When
        sut.sendRecordingStatus(isRecording: isRecording)
        
        // Then
        XCTAssertEqual(sut.lastSentMessage?["isRecording"] as? Bool, isRecording)
    }
    
    func testSendTranscriptionRequest() {
        // Given
        let audioData = Data([0x01, 0x02, 0x03])
        
        // When
        sut.sendTranscriptionRequest(audioData: audioData)
        
        // Then
        XCTAssertNotNil(sut.lastSentMessage?["audioData"])
        XCTAssertEqual(sut.lastSentMessage?["requestType"] as? String, "transcribe")
    }
    
    // MARK: - Message Receiving Tests
    
    func testReceiveTranscriptionUpdate() {
        // Given
        let transcriptionText = "Hello, world!"
        let message: [String: Any] = [
            "type": "transcription",
            "text": transcriptionText,
            "timestamp": Date()
        ]
        
        // When
        sut.session(WCSession.default, didReceiveMessage: message)
        
        // Then
        XCTAssertEqual(sut.lastReceivedTranscription?.text, transcriptionText)
        XCTAssertFalse(sut.transcriptions.isEmpty)
    }
    
    func testReceiveConnectionStatus() {
        // Given
        let message: [String: Any] = [
            "type": "connectionStatus",
            "isConnected": true
        ]
        
        // When
        sut.session(WCSession.default, didReceiveMessage: message)
        
        // Then
        XCTAssertTrue(sut.isPhoneConnected)
    }
}