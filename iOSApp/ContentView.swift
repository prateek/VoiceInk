import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "waveform")
                .imageScale(.large)
            Text("VoiceInk for iOS / iPadOS")
                .font(.headline)
            Text("Install the keyboard and start transcribing.")
                .foregroundColor(.secondary)
        }
        .padding()
    }
}
