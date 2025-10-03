import Foundation
import AVFoundation
import Speech
import os

class IOSSpeechTranscriptionService: TranscriptionService {
    private let logger = Logger(subsystem: "com.prakashjoshipax.voiceink", category: "IOSSpeechTranscriptionService")

    func transcribe(audioURL: URL, model: any TranscriptionModel) async throws -> String {
        // Allow this service to be used for .nativeApple on iOS
        guard model.provider == .nativeApple || model.provider == .custom || model.provider == .groq || model.provider == .deepgram || model.provider == .mistral || model.provider == .gemini else {
            throw CloudTranscriptionError.unsupportedProvider
        }

        try await requestPermissions()

        let recognizer = SFSpeechRecognizer(locale: Locale(identifier: mapToAppleLocale(UserDefaults.standard.string(forKey: "SelectedLanguage") ?? "en")))
        guard let recognizer, recognizer.isAvailable else {
            logger.error("Speech recognizer not available for locale")
            throw NSError(domain: "Speech", code: -1)
        }

        let request = SFSpeechURLRecognitionRequest(audioURL)
        request.shouldReportPartialResults = false

        return try await withCheckedThrowingContinuation { continuation in
            recognizer.recognitionTask(with: request) { result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                if let result = result, result.isFinal {
                    continuation.resume(returning: result.bestTranscription.formattedString)
                }
            }
        }
    }

    private func requestPermissions() async throws {
        let audioGranted = try await AVAudioApplication.requestRecordPermission()
        let speechAuth = try await SFSpeechRecognizer.requestAuthorization()
        guard audioGranted == true else { throw NSError(domain: "Microphone", code: 1) }
        guard speechAuth == .authorized else { throw NSError(domain: "SpeechAuth", code: 1) }
    }

    private func mapToAppleLocale(_ simpleCode: String) -> String {
        let mapping: [String: String] = [
            "en": "en-US",
            "es": "es-ES",
            "fr": "fr-FR",
            "de": "de-DE",
            "ar": "ar-SA",
            "it": "it-IT",
            "ja": "ja-JP",
            "ko": "ko-KR",
            "pt": "pt-BR",
            "yue": "yue-CN",
            "zh": "zh-CN"
        ]
        return mapping[simpleCode] ?? "en-US"
    }
}
