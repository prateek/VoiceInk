import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = RecorderViewModel()

    var body: some View {
        VStack(spacing: 8) {
            Text(viewModel.statusText)
                .font(.footnote)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 4)

            Button(action: { viewModel.toggleRecording() }) {
                Text(viewModel.isRecording ? "Stop" : "Record")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)

            if let transcript = viewModel.transcript, !transcript.isEmpty {
                ScrollView {
                    Text(transcript)
                        .font(.caption2)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
