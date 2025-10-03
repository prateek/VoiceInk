import SwiftUI
import WatchKit

struct RecordingView: View {
    @EnvironmentObject var recordingManager: WatchRecordingManager
    @EnvironmentObject var connectivityManager: WatchConnectivityManager
    @EnvironmentObject var transcriptionManager: WatchTranscriptionManager
    
    @State private var showingPermissionAlert = false
    @State private var hapticFeedback = WKHapticType.start
    
    private let recordButtonSize: CGFloat = 80
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 20) {
                // Status indicator
                HStack {
                    Circle()
                        .fill(connectivityManager.isPhoneConnected ? Color.green : Color.orange)
                        .frame(width: 8, height: 8)
                    
                    Text(connectivityManager.isPhoneConnected ? "Phone Connected" : "Local Mode")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                
                Spacer()
                
                // Recording button and visualization
                ZStack {
                    // Audio level visualization
                    if recordingManager.isRecording {
                        AudioLevelView(level: recordingManager.audioLevel)
                            .frame(width: recordButtonSize + 40, height: recordButtonSize + 40)
                    }
                    
                    // Record button
                    Button(action: toggleRecording) {
                        ZStack {
                            Circle()
                                .fill(recordingManager.isRecording ? Color.red : Color.white)
                                .frame(width: recordButtonSize, height: recordButtonSize)
                            
                            if recordingManager.isRecording {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white)
                                    .frame(width: 24, height: 24)
                            } else {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: recordButtonSize - 20, height: recordButtonSize - 20)
                            }
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    .scaleEffect(recordingManager.isRecording ? 0.9 : 1.0)
                    .animation(.easeInOut(duration: 0.1), value: recordingManager.isRecording)
                }
                
                // Duration display
                if recordingManager.isRecording {
                    Text(timeString(from: recordingManager.recordingDuration))
                        .font(.system(.title3, design: .monospaced))
                        .foregroundColor(.white)
                } else {
                    Text("Tap to Record")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .navigationBarHidden(true)
        .alert("Microphone Permission", isPresented: $showingPermissionAlert) {
            Button("Open Settings") {
                // Open settings on watch
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("VoiceInk needs microphone access to record audio.")
        }
    }
    
    private func toggleRecording() {
        if recordingManager.isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }
    
    private func startRecording() {
        WKInterfaceDevice.current().play(hapticFeedback)
        
        recordingManager.requestMicrophonePermission { granted in
            if granted {
                recordingManager.startRecording { success in
                    if success {
                        connectivityManager.sendRecordingStatus(isRecording: true)
                    }
                }
            } else {
                showingPermissionAlert = true
            }
        }
    }
    
    private func stopRecording() {
        WKInterfaceDevice.current().play(.stop)
        
        if let audioData = recordingManager.stopRecording() {
            connectivityManager.sendRecordingStatus(isRecording: false)
            
            // Start processing
            transcriptionManager.startProcessing(audioData: audioData)
            
            // Send to phone if connected, otherwise process locally
            if connectivityManager.isPhoneConnected {
                connectivityManager.sendTranscriptionRequest(audioData: audioData)
            } else {
                // For now, just complete with placeholder
                // In a real app, you'd process locally with Whisper
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    transcriptionManager.completeProcessing(text: "Local transcription would go here")
                }
            }
        }
    }
    
    private func timeString(from duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        let milliseconds = Int((duration.truncatingRemainder(dividingBy: 1)) * 10)
        return String(format: "%02d:%02d.%d", minutes, seconds, milliseconds)
    }
}

// Audio level visualization
struct AudioLevelView: View {
    let level: Float
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.red.opacity(0.3), lineWidth: 2)
            
            Circle()
                .trim(from: 0, to: CGFloat(level))
                .stroke(Color.red, lineWidth: 3)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.05), value: level)
        }
    }
}