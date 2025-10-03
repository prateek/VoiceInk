//
//  WatchRecorderViewModel.swift
//  VoiceInkWatch
//
//  Created on 2025-10-03.
//

import Foundation
import AVFoundation
import Observation

@MainActor
@Observable
class WatchRecorderViewModel {
    private(set) var isRecording = false
    private(set) var recordingDuration: TimeInterval = 0.0
    private(set) var transcriptionText: String?
    private(set) var errorMessage: String?
    
    private var recorder: AVAudioRecorder?
    private var recordingTimer: Timer?
    private var recordingStartTime: Date?
    private let connectivityManager = WatchConnectivityManager()
    
    func startRecording() async {
        guard !isRecording else { return }
        
        do {
            let audioURL = getAudioFileURL()
            
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatLinearPCM),
                AVSampleRateKey: 16000.0,
                AVNumberOfChannelsKey: 1,
                AVLinearPCMBitDepthKey: 16,
                AVLinearPCMIsFloatKey: false,
                AVLinearPCMIsBigEndianKey: false,
                AVLinearPCMIsNonInterleaved: false
            ]
            
            recorder = try AVAudioRecorder(url: audioURL, settings: settings)
            recorder?.prepareToRecord()
            recorder?.record()
            
            isRecording = true
            recordingStartTime = Date()
            recordingDuration = 0.0
            errorMessage = nil
            
            startDurationTimer()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func stopRecording() async {
        guard isRecording else { return }
        
        recorder?.stop()
        recordingTimer?.invalidate()
        recordingTimer = nil
        isRecording = false
        
        // Send audio to macOS for transcription
        if let audioURL = recorder?.url,
           let audioData = try? Data(contentsOf: audioURL) {
            _ = await connectivityManager.sendAudioForTranscription(audioData)
        }
    }
    
    private func startDurationTimer() {
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let startTime = self.recordingStartTime else { return }
            self.recordingDuration = Date().timeIntervalSince(startTime)
        }
    }
    
    private func getAudioFileURL() -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        let fileName = "watch_recording_\(UUID().uuidString).wav"
        return tempDir.appendingPathComponent(fileName)
    }
}
