import AVFoundation
import Combine
import Speech

// A separate on-device recognizer puts the words into the private editor.
// The question is never submitted automatically.
@MainActor
final class SpokenQuestion: ObservableObject {
    enum Phase { case idle, preparing, listening, finishing }
    @Published private(set) var phase: Phase = .idle
    @Published private(set) var hint = ""
    private var engine: AVAudioEngine?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var recognition: SFSpeechRecognitionTask?
    private var recognizer: SFSpeechRecognizer?
    private var token: UUID?
    private var timer: Task<Void, Never>?
    private weak var controller: TeamTalkConnectionController?
    private var text = ""
    private var apply: ((String) -> Void)?

    func start(controller: TeamTalkConnectionController?, apply: @escaping (String) -> Void) {
        guard phase == .idle else { return }
        let id = UUID()
        token = id
        self.controller = controller
        self.apply = apply
        phase = .preparing
        hint = "Checking microphone and speech access…"
        Task {
            guard let service = SFSpeechRecognizer(locale: Locale.current),
                  service.supportsOnDeviceRecognition else {
                finish(id, message: "On-device recognition is unavailable for this language.")
                return
            }
            var auth = SFSpeechRecognizer.authorizationStatus()
            if auth == .notDetermined {
                auth = await withCheckedContinuation { result in
                    SFSpeechRecognizer.requestAuthorization { result.resume(returning: $0) }
                }
            }
            guard token == id else { return }
            guard auth == .authorized, service.isAvailable else {
                finish(id, message: "Speech recognition unavailable. Type your question instead.")
                return
            }
            let allowed: Bool = await withCheckedContinuation { result in
                MicrophonePermission.shared.check { result.resume(returning: $0) }
            }
            guard token == id else { return }
            guard allowed else { finish(id, message: "Microphone access is off."); return }
            if let controller {
                let ready = await controller.beginPrivateQuestion(id)
                guard token == id else { controller.endPrivateQuestion(id); return }
                guard ready else {
                    finish(id, message: "Mute your TeamTalk mic and stop streaming before dictating.")
                    return
                }
            }
            listen(id, service: service)
        }
    }

    private func listen(_ id: UUID, service: SFSpeechRecognizer) {
        let audio = AVAudioEngine()
        let input = audio.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            finish(id, message: "No microphone is available.")
            return
        }
        let job = SFSpeechAudioBufferRecognitionRequest()
        job.requiresOnDeviceRecognition = true
        job.shouldReportPartialResults = true
        request = job
        recognizer = service
        engine = audio
        Self.tap(input, format: format, request: job)
        recognition = service.recognitionTask(with: job) { [weak self] result, error in
            let words = result?.bestTranscription.formattedString
            let done = result?.isFinal == true || error != nil
            let failure = error?.localizedDescription
            Task { @MainActor in
                guard let self, self.token == id else { return }
                if let words, !words.isEmpty { self.text = words }
                if done { self.finish(id, message: failure, keep: true) }
            }
        }
        do { try audio.start() }
        catch { finish(id, message: error.localizedDescription); return }
        phase = .listening
        hint = "Listening on the Mac’s default microphone. Choose Finish speaking when ready."
        timer = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 30_000_000_000)
            if !Task.isCancelled, self?.token == id { self?.stop() }
        }
    }

    private nonisolated static func tap(_ node: AVAudioInputNode, format: AVAudioFormat,
                                        request: SFSpeechAudioBufferRecognitionRequest) {
        node.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }
    }

    private func closeMic() {
        guard let engine else { return }
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        self.engine = nil
    }

    func stop() {
        guard let id = token, phase == .listening else { return }
        closeMic()
        phase = .finishing
        hint = "Finishing dictation…"
        timer?.cancel()
        timer = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            if !Task.isCancelled { self?.finish(id, message: nil, keep: true) }
        }
    }

    func cancel() {
        if let token { finish(token, message: "") }
        hint = ""
    }

    private func finish(_ id: UUID, message: String?, keep: Bool = false) {
        guard token == id else { return }
        token = nil
        timer?.cancel()
        closeMic()
        recognition?.cancel()
        recognition = nil
        request = nil
        recognizer = nil
        controller?.endPrivateQuestion(id)
        if keep, !text.isEmpty {
            apply?(text)
            hint = "Review your question, then choose Ask."
        } else { hint = message ?? "No speech detected." }
        apply = nil
        text = ""
        phase = .idle
    }
}

extension TeamTalkConnectionController {
    func beginPrivateQuestion(_ id: UUID) async -> Bool {
        await withCheckedContinuation { continuation in
            queue.async { [weak self] in
                guard let self, !self.isEffectivelyTransmittingLocked,
                      !self.mediaStreamingActive, self.privateQuestionID == nil else {
                    continuation.resume(returning: false)
                    return
                }
                self.privateQuestionID = id
                continuation.resume(returning: true)
            }
        }
    }

    func endPrivateQuestion(_ id: UUID) {
        queue.async { [weak self] in
            if self?.privateQuestionID == id { self?.privateQuestionID = nil }
        }
    }
}
