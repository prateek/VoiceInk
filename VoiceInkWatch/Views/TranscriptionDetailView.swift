import SwiftUI

struct TranscriptionDetailView: View {
    let transcription: WatchTranscription
    @EnvironmentObject var transcriptionManager: WatchTranscriptionManager
    @Environment(\.dismiss) var dismiss
    
    @State private var showingDeleteConfirmation = false
    @State private var showingShareSheet = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(transcription.timestamp, style: .date)
                            .font(.caption)
                        Text(transcription.timestamp, style: .time)
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: transcription.source == .local ? "applewatch" : "iphone")
                            Text(transcription.source == .local ? "Watch" : "Phone")
                        }
                        .font(.caption2)
                        
                        if transcription.duration > 0 {
                            Text("\(Int(transcription.duration))s")
                                .font(.caption2)
                        }
                    }
                    .foregroundColor(.secondary)
                }
                
                Divider()
                
                // Transcription text
                Text(transcription.text)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
                
                // Actions
                VStack(spacing: 12) {
                    if transcription.source == .local {
                        Button {
                            shareTranscription()
                        } label: {
                            Label("Share", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    
                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Label("Delete", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                }
                .padding(.top)
            }
            .padding()
        }
        .navigationTitle("Transcription")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Done") {
                    dismiss()
                }
            }
        }
        .confirmationDialog("Delete Transcription?", isPresented: $showingDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                deleteTranscription()
            }
        } message: {
            Text("This action cannot be undone.")
        }
    }
    
    private func shareTranscription() {
        // In a real app, you'd implement sharing functionality
        // For now, we'll just copy to clipboard
        showingShareSheet = true
    }
    
    private func deleteTranscription() {
        transcriptionManager.deleteTranscription(id: transcription.id)
        dismiss()
    }
}