import Foundation
import AVFoundation

final class RecorderViewModel: NSObject, ObservableObject, AVAudioRecorderDelegate {
    @Published var isRecording: Bool = false
    @Published var statusText: String = "Ready"
    @Published var transcript: String? = nil

    private var audioRecorder: AVAudioRecorder?
    private var recordingURL: URL?

    func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }

    private func startRecording() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .default, options: [])
            try session.setActive(true)

            let tmp = FileManager.default.temporaryDirectory
            let url = tmp.appendingPathComponent("recording_\(UUID().uuidString).m4a")
            let settings: [String: Any] = [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVSampleRateKey: 44100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            let recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder.delegate = self
            recorder.record()

            self.audioRecorder = recorder
            self.recordingURL = url
            self.isRecording = true
            self.statusText = "Recording…"
            self.transcript = nil
        } catch {
            self.statusText = "Mic error: \(error.localizedDescription)"
        }
    }

    private func stopRecording() {
        audioRecorder?.stop()
        isRecording = false
        statusText = "Processing…"

        guard let url = recordingURL else {
            statusText = "No file"
            return
        }

        // Placeholder: perform transcription via shared formatter for now
        DispatchQueue.global().async {
            let fake = "This is a significant sentence with many words. This is another sentence that is also significant enough. Short. And one more significant sentence here."
            let formatted = TranscriptionFormatter.format(fake)
            DispatchQueue.main.async {
                self.transcript = formatted
                self.statusText = "Done"
            }
        }
    }
}
