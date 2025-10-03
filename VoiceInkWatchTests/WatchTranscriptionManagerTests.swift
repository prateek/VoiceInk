import XCTest
@testable import VoiceInkWatch

class WatchTranscriptionManagerTests: XCTestCase {
    var sut: WatchTranscriptionManager!
    
    override func setUp() {
        super.setUp()
        sut = WatchTranscriptionManager()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    // MARK: - Initial State Tests
    
    func testInitialState() {
        // Given a new WatchTranscriptionManager
        // Then
        XCTAssertTrue(sut.transcriptions.isEmpty)
        XCTAssertNil(sut.activeTranscription)
        XCTAssertFalse(sut.isProcessing)
    }
    
    // MARK: - Transcription Management Tests
    
    func testAddTranscription() {
        // Given
        let transcription = WatchTranscription(
            id: UUID(),
            text: "Test transcription",
            timestamp: Date(),
            duration: 10.5,
            source: .local
        )
        
        // When
        sut.addTranscription(transcription)
        
        // Then
        XCTAssertEqual(sut.transcriptions.count, 1)
        XCTAssertEqual(sut.transcriptions.first?.text, "Test transcription")
    }
    
    func testUpdateTranscription() {
        // Given
        let transcription = WatchTranscription(
            id: UUID(),
            text: "Original text",
            timestamp: Date(),
            duration: 5.0,
            source: .local
        )
        sut.addTranscription(transcription)
        
        // When
        sut.updateTranscription(id: transcription.id, newText: "Updated text")
        
        // Then
        XCTAssertEqual(sut.transcriptions.first?.text, "Updated text")
    }
    
    func testDeleteTranscription() {
        // Given
        let transcription = WatchTranscription(
            id: UUID(),
            text: "Test",
            timestamp: Date(),
            duration: 3.0,
            source: .local
        )
        sut.addTranscription(transcription)
        
        // When
        sut.deleteTranscription(id: transcription.id)
        
        // Then
        XCTAssertTrue(sut.transcriptions.isEmpty)
    }
    
    // MARK: - Processing Tests
    
    func testStartProcessing() {
        // Given
        let audioData = Data([0x01, 0x02, 0x03])
        
        // When
        sut.startProcessing(audioData: audioData)
        
        // Then
        XCTAssertTrue(sut.isProcessing)
        XCTAssertNotNil(sut.activeTranscription)
        XCTAssertEqual(sut.activeTranscription?.status, .processing)
    }
    
    func testCompleteProcessing() {
        // Given
        let audioData = Data([0x01, 0x02, 0x03])
        sut.startProcessing(audioData: audioData)
        let activeId = sut.activeTranscription?.id
        
        // When
        sut.completeProcessing(text: "Processed text")
        
        // Then
        XCTAssertFalse(sut.isProcessing)
        XCTAssertNil(sut.activeTranscription)
        XCTAssertEqual(sut.transcriptions.first?.text, "Processed text")
        XCTAssertEqual(sut.transcriptions.first?.id, activeId)
    }
    
    func testFailProcessing() {
        // Given
        let audioData = Data([0x01, 0x02, 0x03])
        sut.startProcessing(audioData: audioData)
        
        // When
        let error = NSError(domain: "TestError", code: 1, userInfo: nil)
        sut.failProcessing(error: error)
        
        // Then
        XCTAssertFalse(sut.isProcessing)
        XCTAssertNil(sut.activeTranscription)
        XCTAssertEqual(sut.transcriptions.first?.status, .failed)
    }
    
    // MARK: - Sync Tests
    
    func testMarkAsSynced() {
        // Given
        let transcription = WatchTranscription(
            id: UUID(),
            text: "Test",
            timestamp: Date(),
            duration: 5.0,
            source: .local
        )
        sut.addTranscription(transcription)
        XCTAssertFalse(transcription.isSynced)
        
        // When
        sut.markAsSynced(id: transcription.id)
        
        // Then
        XCTAssertTrue(sut.transcriptions.first?.isSynced ?? false)
    }
    
    func testGetUnsyncedTranscriptions() {
        // Given
        let synced = WatchTranscription(
            id: UUID(),
            text: "Synced",
            timestamp: Date(),
            duration: 2.0,
            source: .local,
            isSynced: true
        )
        let unsynced = WatchTranscription(
            id: UUID(),
            text: "Unsynced",
            timestamp: Date(),
            duration: 3.0,
            source: .local,
            isSynced: false
        )
        
        sut.addTranscription(synced)
        sut.addTranscription(unsynced)
        
        // When
        let unsyncedTranscriptions = sut.getUnsyncedTranscriptions()
        
        // Then
        XCTAssertEqual(unsyncedTranscriptions.count, 1)
        XCTAssertEqual(unsyncedTranscriptions.first?.text, "Unsynced")
    }
    
    // MARK: - Source Filtering Tests
    
    func testFilterBySource() {
        // Given
        let localTranscription = WatchTranscription(
            id: UUID(),
            text: "Local",
            timestamp: Date(),
            duration: 2.0,
            source: .local
        )
        let phoneTranscription = WatchTranscription(
            id: UUID(),
            text: "Phone",
            timestamp: Date(),
            duration: 3.0,
            source: .phone
        )
        
        sut.addTranscription(localTranscription)
        sut.addTranscription(phoneTranscription)
        
        // When
        let localOnly = sut.transcriptions(source: .local)
        let phoneOnly = sut.transcriptions(source: .phone)
        
        // Then
        XCTAssertEqual(localOnly.count, 1)
        XCTAssertEqual(localOnly.first?.text, "Local")
        XCTAssertEqual(phoneOnly.count, 1)
        XCTAssertEqual(phoneOnly.first?.text, "Phone")
    }
}