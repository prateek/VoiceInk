import Foundation
import Combine

class WatchTranscriptionManager: ObservableObject {
    @Published var transcriptions: [WatchTranscription] = []
    @Published var activeTranscription: WatchTranscription?
    @Published var isProcessing: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadTranscriptions()
    }
    
    // MARK: - Transcription Management
    
    func addTranscription(_ transcription: WatchTranscription) {
        transcriptions.append(transcription)
        saveTranscriptions()
    }
    
    func updateTranscription(id: UUID, newText: String) {
        if let index = transcriptions.firstIndex(where: { $0.id == id }) {
            transcriptions[index].text = newText
            saveTranscriptions()
        }
    }
    
    func deleteTranscription(id: UUID) {
        transcriptions.removeAll { $0.id == id }
        saveTranscriptions()
    }
    
    func deleteAllTranscriptions() {
        transcriptions.removeAll()
        saveTranscriptions()
    }
    
    // MARK: - Processing
    
    func startProcessing(audioData: Data) {
        isProcessing = true
        
        let newTranscription = WatchTranscription(
            id: UUID(),
            text: "Processing...",
            timestamp: Date(),
            duration: 0,
            source: .local,
            status: .processing
        )
        
        activeTranscription = newTranscription
        addTranscription(newTranscription)
    }
    
    func completeProcessing(text: String) {
        guard let active = activeTranscription else { return }
        
        if let index = transcriptions.firstIndex(where: { $0.id == active.id }) {
            transcriptions[index].text = text
            transcriptions[index].status = .completed
            saveTranscriptions()
        }
        
        isProcessing = false
        activeTranscription = nil
    }
    
    func failProcessing(error: Error) {
        guard let active = activeTranscription else { return }
        
        if let index = transcriptions.firstIndex(where: { $0.id == active.id }) {
            transcriptions[index].status = .failed
            transcriptions[index].error = error.localizedDescription
            saveTranscriptions()
        }
        
        isProcessing = false
        activeTranscription = nil
    }
    
    // MARK: - Sync Management
    
    func markAsSynced(id: UUID) {
        if let index = transcriptions.firstIndex(where: { $0.id == id }) {
            transcriptions[index].isSynced = true
            saveTranscriptions()
        }
    }
    
    func getUnsyncedTranscriptions() -> [WatchTranscription] {
        return transcriptions.filter { !$0.isSynced }
    }
    
    // MARK: - Filtering
    
    func transcriptions(source: TranscriptionSource) -> [WatchTranscription] {
        return transcriptions.filter { $0.source == source }
    }
    
    func transcriptions(status: TranscriptionStatus) -> [WatchTranscription] {
        return transcriptions.filter { $0.status == status }
    }
    
    // MARK: - Persistence
    
    private func saveTranscriptions() {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(transcriptions) {
            UserDefaults.standard.set(encoded, forKey: "WatchTranscriptions")
        }
    }
    
    private func loadTranscriptions() {
        if let data = UserDefaults.standard.data(forKey: "WatchTranscriptions"),
           let decoded = try? JSONDecoder().decode([WatchTranscription].self, from: data) {
            transcriptions = decoded
        }
    }
}

// MARK: - WatchTranscription Model

struct WatchTranscription: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    let timestamp: Date
    let duration: TimeInterval
    let source: TranscriptionSource
    var status: TranscriptionStatus = .completed
    var isSynced: Bool = false
    var error: String?
    
    init(id: UUID = UUID(),
         text: String,
         timestamp: Date,
         duration: TimeInterval,
         source: TranscriptionSource,
         status: TranscriptionStatus = .completed,
         isSynced: Bool = false) {
        self.id = id
        self.text = text
        self.timestamp = timestamp
        self.duration = duration
        self.source = source
        self.status = status
        self.isSynced = isSynced
    }
}

enum TranscriptionSource: String, Codable {
    case local = "local"
    case phone = "phone"
}

enum TranscriptionStatus: String, Codable {
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
}