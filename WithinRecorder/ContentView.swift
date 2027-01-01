import SwiftUI

struct ContentView: View {
    @StateObject private var recorder = RecorderManager()

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text("Within Recorder")
                        .font(.largeTitle.bold())
                    Text("Start, lock your phone, pocket it, talk.")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 8) {
                    Text(recorder.elapsedText)
                        .font(.system(size: 54, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Text(recorder.statusText)
                        .font(.headline)
                        .foregroundStyle(recorder.isRecording ? .red : .secondary)
                    Text("Segments saved: \(recorder.segmentCount)")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))

                Button {
                    if recorder.isRecording {
                        recorder.stop()
                    } else {
                        recorder.start()
                    }
                } label: {
                    Label(
                        recorder.isRecording ? "Stop recording" : "Start recording",
                        systemImage: recorder.isRecording ? "stop.circle.fill" : "record.circle.fill"
                    )
                    .font(.title2.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                }
                .buttonStyle(.borderedProminent)
                .tint(recorder.isRecording ? .red : .green)

                if !recorder.latestFiles.isEmpty {
                    ShareLink(items: recorder.latestFiles) {
                        Label("Share latest recording files", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                }

                if let error = recorder.errorText {
                    Text(error)
                        .font(.callout)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

                Spacer()

                Text("First test: 1 minute in hand. Second test: 5 minutes locked in pocket.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .navigationTitle("Within")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
