import AVFoundation
import Foundation
import UIKit

@MainActor
final class RecorderManager: NSObject, ObservableObject {
    @Published private(set) var isRecording = false
    @Published private(set) var elapsedSeconds = 0
    @Published private(set) var segmentCount = 0
    @Published private(set) var latestFiles: [URL] = []
    @Published private(set) var statusText = "Ready"
    @Published private(set) var errorText: String?

    // One minute for first tests. Later this can become five minutes.
    private let segmentSeconds = 60

    private var audioRecorder: AVAudioRecorder?
    private var sessionFolder: URL?
    private var segmentIndex = 0
    private var startedAt: Date?
    private var elapsedTimer: Timer?
    private var segmentTimer: Timer?
    private var observers: [NSObjectProtocol] = []

    var elapsedText: String {
        let minutes = elapsedSeconds / 60
        let seconds = elapsedSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    override init() {
        super.init()
        observeAudioSession()
    }

    func start() {
        errorText = nil
        statusText = "Asking for microphone permission..."

        AVAudioApplication.requestRecordPermission { [weak self] granted in
            Task { @MainActor in
                guard let self else { return }
                guard granted else {
                    self.statusText = "Microphone permission denied"
                    self.errorText = "Open Settings, Privacy & Security, Microphone, and allow Within Recorder."
                    return
                }
                self.beginSession()
            }
        }
    }

    func stop() {
        guard isRecording else { return }
        stopCurrentSegment()
        finishSession(status: "Saved. You can share the files.")
    }

    private func beginSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(
                .playAndRecord,
                mode: .default,
                options: [.allowBluetoothHFP, .defaultToSpeaker]
            )
            try session.setActive(true)

            sessionFolder = try makeSessionFolder()
            latestFiles = []
            segmentIndex = 0
            segmentCount = 0
            elapsedSeconds = 0
            startedAt = Date()

            try startNextSegment()
            isRecording = true
            statusText = "Recording. Lock the phone and pocket it."
            startTimers()
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } catch {
            statusText = "Could not start"
            errorText = error.localizedDescription
            isRecording = false
        }
    }

    private func startNextSegment() throws {
        guard let sessionFolder else {
            throw NSError(
                domain: "WithinRecorder",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Recording folder was not created."]
            )
        }

        segmentIndex += 1
        let fileName = String(format: "segment-%03d.m4a", segmentIndex)
        let fileURL = sessionFolder.appendingPathComponent(fileName)

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 16_000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
            AVEncoderBitRateKey: 32_000
        ]

        let recorder = try AVAudioRecorder(url: fileURL, settings: settings)
        recorder.delegate = self
        recorder.isMeteringEnabled = true
        recorder.prepareToRecord()

        guard recorder.record() else {
            throw NSError(
                domain: "WithinRecorder",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "iPhone refused to start recording."]
            )
        }

        audioRecorder = recorder
        latestFiles.append(fileURL)
    }

    private func rollSegment() {
        guard isRecording else { return }
        stopCurrentSegment()
        segmentCount = latestFiles.count

        do {
            try startNextSegment()
            statusText = "Recording. Segment \(segmentIndex) started."
        } catch {
            errorText = "Segment save worked, next segment failed: \(error.localizedDescription)"
            finishSession(status: "Stopped after segment error. Earlier segments are saved.")
        }
    }

    private func stopCurrentSegment() {
        audioRecorder?.stop()
        audioRecorder = nil
        segmentCount = latestFiles.count
    }

    private func finishSession(status: String) {
        elapsedTimer?.invalidate()
        segmentTimer?.invalidate()
        elapsedTimer = nil
        segmentTimer = nil
        isRecording = false
        statusText = status
        segmentCount = latestFiles.count

        do {
            try AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
        } catch {
            // The files are already saved. Do not hide that success behind a session error.
        }

        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    private func startTimers() {
        elapsedTimer?.invalidate()
        segmentTimer?.invalidate()

        elapsedTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, let startedAt = self.startedAt else { return }
                self.elapsedSeconds = max(0, Int(Date().timeIntervalSince(startedAt)))
            }
        }

        segmentTimer = Timer.scheduledTimer(withTimeInterval: TimeInterval(segmentSeconds), repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.rollSegment()
            }
        }
    }

    private func makeSessionFolder() throws -> URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HHmmss"
        let folder = documents
            .appendingPathComponent("WithinRecordings", isDirectory: true)
            .appendingPathComponent(formatter.string(from: Date()), isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    private func observeAudioSession() {
        let center = NotificationCenter.default

        let interruption = center.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notification in
            Task { @MainActor in
                self?.handleInterruption(notification)
            }
        }

        let routeChange = center.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.isRecording else { return }
                self.statusText = "Audio route changed. Still recording if timer moves."
            }
        }

        observers = [interruption, routeChange]
    }

    private func handleInterruption(_ notification: Notification) {
        guard isRecording,
              let rawType = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: rawType) else {
            return
        }

        switch type {
        case .began:
            statusText = "Interrupted. Saved segments are safe."
            errorText = "Recording was interrupted by a call or other audio."
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .ended:
            let rawOptions = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: rawOptions)
            if options.contains(.shouldResume) {
                do {
                    try AVAudioSession.sharedInstance().setActive(true)
                    if audioRecorder?.isRecording == false {
                        audioRecorder?.record()
                    }
                    statusText = "Recording resumed after interruption."
                } catch {
                    errorText = "Could not resume after interruption: \(error.localizedDescription)"
                    stopCurrentSegment()
                    finishSession(status: "Stopped after interruption. Saved segments are safe.")
                }
            } else {
                stopCurrentSegment()
                finishSession(status: "Stopped after interruption. Saved segments are safe.")
            }
        @unknown default:
            break
        }
    }
}

extension RecorderManager: AVAudioRecorderDelegate {
    nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        Task { @MainActor in
            self.errorText = error?.localizedDescription ?? "Recording encode error."
            self.statusText = "Recording error. Earlier segments are saved."
        }
    }
}
