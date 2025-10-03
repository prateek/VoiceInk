import UIKit
import SwiftUI
import AVFoundation
import Speech

class KeyboardViewController: UIInputViewController {
    @IBOutlet var nextKeyboardButton: UIButton!
    
    private var keyboardView: UIHostingController<KeyboardView>?
    private var keyboardViewModel: KeyboardViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Initialize view model
        keyboardViewModel = KeyboardViewModel(textDocumentProxy: textDocumentProxy)
        
        // Create SwiftUI keyboard view
        let swiftUIView = KeyboardView(viewModel: keyboardViewModel, inputViewController: self)
        keyboardView = UIHostingController(rootView: swiftUIView)
        
        if let keyboardView = keyboardView {
            addChild(keyboardView)
            view.addSubview(keyboardView.view)
            keyboardView.view.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                keyboardView.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                keyboardView.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                keyboardView.view.topAnchor.constraint(equalTo: view.topAnchor),
                keyboardView.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
            
            keyboardView.didMove(toParent: self)
        }
        
        // Setup next keyboard button
        setupNextKeyboardButton()
    }
    
    private func setupNextKeyboardButton() {
        nextKeyboardButton = UIButton(type: .system)
        nextKeyboardButton.setTitle(NSLocalizedString("Next Keyboard", comment: "Title for 'Next Keyboard' button"), for: [])
        nextKeyboardButton.sizeToFit()
        nextKeyboardButton.translatesAutoresizingMaskIntoConstraints = false
        nextKeyboardButton.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
        
        // The button will be added by the SwiftUI view
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
    }
    
    override func textWillChange(_ textInput: UITextInput?) {
        // The app is about to change the document's contents. Perform any preparation here.
    }
    
    override func textDidChange(_ textInput: UITextInput?) {
        // The app has just changed the document's contents, the document context has been updated.
    }
}

// SwiftUI View for the keyboard
struct KeyboardView: View {
    @ObservedObject var viewModel: KeyboardViewModel
    weak var inputViewController: KeyboardViewController?
    
    @State private var keyboardHeight: CGFloat = 260
    
    var body: some View {
        VStack(spacing: 0) {
            // Top bar with app branding and controls
            HStack {
                Image(systemName: "waveform")
                    .foregroundColor(.accentColor)
                Text("VoiceInk")
                    .font(.headline)
                
                Spacer()
                
                // Next keyboard button
                Button(action: {
                    inputViewController?.advanceToNextInputMode()
                }) {
                    Image(systemName: "globe")
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(UIColor.systemGray6))
            
            // Main keyboard area
            if viewModel.isRecording {
                RecordingView(viewModel: viewModel)
                    .frame(maxHeight: .infinity)
            } else if viewModel.hasRecentTranscription {
                TranscriptionView(viewModel: viewModel)
                    .frame(maxHeight: .infinity)
            } else {
                MainKeyboardView(viewModel: viewModel)
                    .frame(maxHeight: .infinity)
            }
        }
        .frame(height: keyboardHeight)
        .background(Color(UIColor.systemBackground))
    }
}

// Main keyboard interface
struct MainKeyboardView: View {
    @ObservedObject var viewModel: KeyboardViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            // Voice input button
            Button(action: {
                viewModel.startRecording()
            }) {
                VStack(spacing: 8) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                    Text("Tap to speak")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                .frame(width: 120, height: 120)
                .background(
                    Circle()
                        .fill(Color.accentColor)
                        .shadow(radius: 4)
                )
            }
            .disabled(!viewModel.canRecord)
            
            // Quick actions
            HStack(spacing: 20) {
                QuickActionButton(icon: "text.quote", title: "Quote") {
                    viewModel.insertText("\"\"")
                }
                
                QuickActionButton(icon: "list.bullet", title: "List") {
                    viewModel.insertText("• ")
                }
                
                QuickActionButton(icon: "number", title: "Number") {
                    viewModel.insertText("1. ")
                }
                
                QuickActionButton(icon: "questionmark.circle", title: "Question") {
                    viewModel.insertText("? ")
                }
            }
            
            // Recent transcriptions button
            if viewModel.hasTranscriptionHistory {
                Button(action: {
                    viewModel.showTranscriptionHistory()
                }) {
                    HStack {
                        Image(systemName: "clock.arrow.circlepath")
                        Text("Recent transcriptions")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
            }
        }
        .padding()
    }
}

// Recording interface
struct RecordingView: View {
    @ObservedObject var viewModel: KeyboardViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            // Recording indicator
            HStack(spacing: 4) {
                ForEach(0..<5) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.red)
                        .frame(width: 4, height: CGFloat.random(in: 10...40))
                        .animation(
                            Animation.easeInOut(duration: 0.5)
                                .repeatForever()
                                .delay(Double(index) * 0.1),
                            value: viewModel.audioLevel
                        )
                }
            }
            .frame(height: 40)
            
            Text("Recording...")
                .font(.headline)
                .foregroundColor(.red)
            
            Text(viewModel.formattedRecordingTime)
                .font(.system(.body, design: .monospaced))
                .foregroundColor(.secondary)
            
            // Stop button
            Button(action: {
                viewModel.stopRecording()
            }) {
                Image(systemName: "stop.fill")
                    .font(.system(size: 30))
                    .foregroundColor(.white)
                    .frame(width: 80, height: 80)
                    .background(
                        Circle()
                            .fill(Color.red)
                    )
            }
        }
        .padding()
    }
}

// Transcription result view
struct TranscriptionView: View {
    @ObservedObject var viewModel: KeyboardViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            ScrollView {
                Text(viewModel.lastTranscription)
                    .padding()
                    .background(Color(UIColor.systemGray6))
                    .cornerRadius(8)
            }
            .frame(maxHeight: 120)
            
            HStack(spacing: 16) {
                Button(action: {
                    viewModel.insertTranscription()
                }) {
                    Label("Insert", systemImage: "text.insert")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
                
                Button(action: {
                    viewModel.cancelTranscription()
                }) {
                    Label("Cancel", systemImage: "xmark")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(UIColor.systemGray5))
                        .foregroundColor(.primary)
                        .cornerRadius(8)
                }
            }
        }
        .padding()
    }
}

// Quick action button component
struct QuickActionButton: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(title)
                    .font(.caption2)
            }
            .frame(width: 60, height: 60)
            .background(Color(UIColor.systemGray5))
            .cornerRadius(8)
        }
        .foregroundColor(.primary)
    }
}