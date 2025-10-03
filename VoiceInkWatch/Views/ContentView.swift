//
//  ContentView.swift
//  VoiceInkWatch
//
//  Created on 2025-10-03.
//

import SwiftUI

struct ContentView: View {
    @State private var viewModel = WatchRecorderViewModel()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("VoiceInk")
                    .font(.headline)
                
                if viewModel.isRecording {
                    RecordingView(duration: viewModel.recordingDuration)
                } else {
                    IdleView()
                }
                
                RecordButton(isRecording: viewModel.isRecording) {
                    if viewModel.isRecording {
                        Task {
                            await viewModel.stopRecording()
                        }
                    } else {
                        Task {
                            await viewModel.startRecording()
                        }
                    }
                }
                
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }
                
                if let transcription = viewModel.transcriptionText {
                    ScrollView {
                        Text(transcription)
                            .font(.caption)
                            .padding()
                    }
                }
            }
            .padding()
        }
    }
}

struct RecordingView: View {
    let duration: TimeInterval
    
    var body: some View {
        VStack {
            Image(systemName: "waveform")
                .font(.system(size: 40))
                .foregroundColor(.red)
                .symbolEffect(.pulse)
            
            Text(formatDuration(duration))
                .font(.title3)
                .monospacedDigit()
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct IdleView: View {
    var body: some View {
        VStack {
            Image(systemName: "mic.fill")
                .font(.system(size: 40))
                .foregroundColor(.gray)
            
            Text("Ready to record")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct RecordButton: View {
    let isRecording: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Circle()
                .fill(isRecording ? Color.red : Color.blue)
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
}
