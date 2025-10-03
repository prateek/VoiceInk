import SwiftUI

struct TranscriptionsListView: View {
    @EnvironmentObject var transcriptionManager: WatchTranscriptionManager
    @EnvironmentObject var connectivityManager: WatchConnectivityManager
    
    @State private var selectedTranscription: WatchTranscription?
    
    var body: some View {
        NavigationView {
            ScrollView {
                if transcriptionManager.transcriptions.isEmpty {
                    EmptyStateView()
                        .padding(.top, 40)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(transcriptionManager.transcriptions.reversed()) { transcription in
                            TranscriptionRowView(transcription: transcription)
                                .onTapGesture {
                                    selectedTranscription = transcription
                                }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Transcriptions")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    if !transcriptionManager.getUnsyncedTranscriptions().isEmpty {
                        Button {
                            syncTranscriptions()
                        } label: {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
        .sheet(item: $selectedTranscription) { transcription in
            TranscriptionDetailView(transcription: transcription)
        }
    }
    
    private func syncTranscriptions() {
        let unsynced = transcriptionManager.getUnsyncedTranscriptions()
        for transcription in unsynced {
            connectivityManager.syncTranscription(transcription)
            transcriptionManager.markAsSynced(id: transcription.id)
        }
    }
}

struct TranscriptionRowView: View {
    let transcription: WatchTranscription
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: transcription.source == .local ? "applewatch" : "iphone")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text(transcription.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if !transcription.isSynced && transcription.source == .local {
                    Image(systemName: "cloud.slash")
                        .font(.caption2)
                        .foregroundColor(.orange)
                }
            }
            
            Text(transcription.text)
                .font(.footnote)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            
            if transcription.status == .processing {
                ProgressView()
                    .scaleEffect(0.7)
                    .frame(height: 10)
            } else if transcription.status == .failed {
                Label("Failed", systemImage: "exclamationmark.triangle")
                    .font(.caption2)
                    .foregroundColor(.red)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "mic.slash")
                .font(.system(size: 40))
                .foregroundColor(.gray)
            
            Text("No Transcriptions")
                .font(.headline)
            
            Text("Record audio to see transcriptions here")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}