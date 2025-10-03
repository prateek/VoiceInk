import SwiftUI
import SwiftData

struct TranscriptionHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TranscriptioniOS.date, order: .reverse) private var transcriptions: [TranscriptioniOS]
    @State private var searchText = ""
    @State private var selectedTranscription: TranscriptioniOS?
    @State private var showingDeleteAlert = false
    @State private var transcriptionToDelete: TranscriptioniOS?
    
    var filteredTranscriptions: [TranscriptioniOS] {
        if searchText.isEmpty {
            return transcriptions
        } else {
            return transcriptions.filter { $0.text.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationView {
            List {
                if filteredTranscriptions.isEmpty {
                    ContentUnavailableView(
                        "No Transcriptions",
                        systemImage: "mic.slash",
                        description: Text("Start recording to see your transcription history")
                    )
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(filteredTranscriptions) { transcription in
                        TranscriptionRow(transcription: transcription)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedTranscription = transcription
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    transcriptionToDelete = transcription
                                    showingDeleteAlert = true
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                
                                Button {
                                    toggleFavorite(transcription)
                                } label: {
                                    Label(
                                        transcription.isFavorite ? "Unfavorite" : "Favorite",
                                        systemImage: transcription.isFavorite ? "star.slash" : "star"
                                    )
                                }
                                .tint(.yellow)
                            }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search transcriptions")
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: exportAllTranscriptions) {
                            Label("Export All", systemImage: "square.and.arrow.up")
                        }
                        
                        Button(role: .destructive, action: clearAllTranscriptions) {
                            Label("Clear All", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(item: $selectedTranscription) { transcription in
                TranscriptionDetailView(transcription: transcription)
            }
            .alert("Delete Transcription", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    if let transcription = transcriptionToDelete {
                        deleteTranscription(transcription)
                    }
                }
            } message: {
                Text("Are you sure you want to delete this transcription?")
            }
        }
    }
    
    private func toggleFavorite(_ transcription: TranscriptioniOS) {
        transcription.isFavorite.toggle()
        try? modelContext.save()
    }
    
    private func deleteTranscription(_ transcription: TranscriptioniOS) {
        modelContext.delete(transcription)
        try? modelContext.save()
    }
    
    private func clearAllTranscriptions() {
        for transcription in transcriptions {
            modelContext.delete(transcription)
        }
        try? modelContext.save()
    }
    
    private func exportAllTranscriptions() {
        let text = transcriptions.map { transcription in
            """
            Date: \(transcription.date.formatted())
            Duration: \(formatDuration(transcription.duration))
            \(transcription.text)
            ---
            """
        }.joined(separator: "\n\n")
        
        let activityVC = UIActivityViewController(
            activityItems: [text],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct TranscriptionRow: View {
    let transcription: TranscriptioniOS
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(transcription.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if transcription.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundColor(.yellow)
                }
                
                Spacer()
                
                Text(formatDuration(transcription.duration))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(transcription.text)
                .lineLimit(3)
                .font(.body)
            
            if let appName = transcription.appName {
                Label(appName, systemImage: "app")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct TranscriptionDetailView: View {
    let transcription: TranscriptioniOS
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Metadata
                    VStack(alignment: .leading, spacing: 8) {
                        Label(transcription.date.formatted(date: .complete, time: .standard), systemImage: "calendar")
                        Label("Duration: \(formatDuration(transcription.duration))", systemImage: "timer")
                        
                        if let appName = transcription.appName {
                            Label("App: \(appName)", systemImage: "app")
                        }
                    }
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
                    .background(Color(UIColor.systemGray6))
                    .cornerRadius(10)
                    
                    // Transcription text
                    Text(transcription.text)
                        .font(.body)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Actions
                    HStack(spacing: 16) {
                        Button(action: copyText) {
                            Label("Copy", systemImage: "doc.on.doc")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.accentColor)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        
                        Button(action: shareText) {
                            Label("Share", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.accentColor)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Transcription")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func copyText() {
        UIPasteboard.general.string = transcription.text
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    private func shareText() {
        let activityVC = UIActivityViewController(
            activityItems: [transcription.text],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}