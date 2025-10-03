import UIKit
import SwiftUI
import Speech

class KeyboardViewController: UIInputViewController {
    private var hosting: UIHostingController<KeyboardRootView>?

    override func viewDidLoad() {
        super.viewDidLoad()
        let root = KeyboardRootView(textDocumentProxy: textDocumentProxy)
        let hosting = UIHostingController(rootView: root)
        self.hosting = hosting
        addChild(hosting)
        hosting.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hosting.view)
        NSLayoutConstraint.activate([
            hosting.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hosting.view.topAnchor.constraint(equalTo: view.topAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        hosting.didMove(toParent: self)
    }
}

struct KeyboardRootView: View {
    weak var textDocumentProxy: UITextDocumentProxy?
    @State private var isRecording = false
    @State private var transcribed = ""

    var body: some View {
        HStack(spacing: 12) {
            Button(action: toggleDictation) {
                Image(systemName: isRecording ? "stop.circle.fill" : "mic.circle.fill")
                    .font(.system(size: 28))
            }
            .buttonStyle(.plain)
            .tint(isRecording ? .red : .accentColor)

            ScrollView(.horizontal, showsIndicators: false) {
                Text(transcribed).lineLimit(1)
            }

            Button("Insert") {
                insertText(transcribed + " ")
                transcribed = ""
            }
            .disabled(transcribed.isEmpty)
        }
        .padding(.horizontal, 10)
        .frame(height: 50)
    }

    private func toggleDictation() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }

    private var audioEngine = AVAudioEngine()
    private var request = SFSpeechAudioBufferRecognitionRequest()
    private var task: SFSpeechRecognitionTask?

    private func startRecording() {
        SFSpeechRecognizer.requestAuthorization { auth in
            guard auth == .authorized else { return }
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                guard granted else { return }
                start()
            }
        }
    }

    private func start() {
        let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        guard let recognizer else { return }
        request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }

        audioEngine.prepare()
        try? audioEngine.start()
        isRecording = true

        task = recognizer.recognitionTask(with: request) { result, error in
            if let result = result {
                transcribed = result.bestTranscription.formattedString
            }
            if error != nil || (result?.isFinal ?? false) {
                stopRecording()
            }
        }
    }

    private func stopRecording() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request.endAudio()
        task?.cancel()
        isRecording = false
    }

    private func insertText(_ text: String) {
        textDocumentProxy?.insertText(text)
    }
}
