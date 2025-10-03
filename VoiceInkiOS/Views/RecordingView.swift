import SwiftUI
import AVFoundation

struct RecordingView: View {
    @EnvironmentObject var whisperState: WhisperStateiOS
    @State private var showingSettings = false
    @State private var animationScale: CGFloat = 1.0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Status text
                Text(statusText)
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .padding(.top, 40)
                
                Spacer()
                
                // Recording button
                ZStack {
                    // Outer ring animation
                    if whisperState.isRecording {
                        Circle()
                            .stroke(Color.accentColor.opacity(0.3), lineWidth: 2)
                            .scaleEffect(animationScale)
                            .opacity(2 - animationScale)
                            .animation(
                                Animation.easeOut(duration: 1.5)
                                    .repeatForever(autoreverses: false),
                                value: animationScale
                            )
                            .onAppear {
                                animationScale = 2
                            }
                    }
                    
                    // Main button
                    Button(action: toggleRecording) {
                        ZStack {
                            Circle()
                                .fill(whisperState.isRecording ? Color.red : Color.accentColor)
                                .frame(width: 180, height: 180)
                                .shadow(radius: whisperState.isRecording ? 20 : 10)
                            
                            if whisperState.isRecording {
                                // Stop icon
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.white)
                                    .frame(width: 60, height: 60)
                            } else {
                                // Microphone icon
                                Image(systemName: "mic.fill")
                                    .font(.system(size: 80))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .disabled(whisperState.isTranscribing || !whisperState.isModelLoaded)
                    .scaleEffect(whisperState.isRecording ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.2), value: whisperState.isRecording)
                    
                    // Audio level indicator
                    if whisperState.isRecording {
                        Circle()
                            .trim(from: 0, to: CGFloat(whisperState.audioLevel))
                            .stroke(Color.white.opacity(0.8), lineWidth: 4)
                            .frame(width: 200, height: 200)
                            .rotationEffect(.degrees(-90))
                            .animation(.easeOut(duration: 0.1), value: whisperState.audioLevel)
                    }
                }
                
                // Recording duration
                if whisperState.isRecording {
                    Text(formatDuration(whisperState.recordingDuration))
                        .font(.system(.title3, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                
                // Transcription result
                if !whisperState.currentTranscription.isEmpty {
                    ScrollView {
                        Text(whisperState.currentTranscription)
                            .padding()
                            .background(Color(UIColor.systemGray6))
                            .cornerRadius(12)
                            .padding(.horizontal)
                    }
                    .frame(maxHeight: 200)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    
                    // Action buttons
                    HStack(spacing: 20) {
                        Button(action: copyTranscription) {
                            Label("Copy", systemImage: "doc.on.doc")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.accentColor)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        
                        Button(action: shareTranscription) {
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
                
                Spacer()
            }
            .navigationTitle("VoiceInk")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingSettings = true }) {
                        Image(systemName: "gear")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsViewiOS()
            }
        }
    }
    
    private var statusText: String {
        if !whisperState.isModelLoaded {
            return "Loading model..."
        } else if whisperState.isTranscribing {
            return "Transcribing..."
        } else if whisperState.isRecording {
            return "Listening..."
        } else {
            return "Tap to start recording"
        }
    }
    
    private func toggleRecording() {
        if whisperState.isRecording {
            whisperState.stopRecording()
        } else {
            whisperState.startRecording()
        }
    }
    
    private func copyTranscription() {
        UIPasteboard.general.string = whisperState.currentTranscription
        // Show feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    private func shareTranscription() {
        let activityVC = UIActivityViewController(
            activityItems: [whisperState.currentTranscription],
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