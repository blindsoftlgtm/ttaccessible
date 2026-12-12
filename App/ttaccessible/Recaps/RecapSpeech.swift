import AVFoundation
import Speech
import Foundation

// Shared by the voice pump and the local input queue. No speech API calls,
// disk writes or conversions take place on those queues.
nonisolated final class RecapAudioInput: @unchecked Sendable {
    nonisolated struct Sink: Sendable {
        let speakers: [Int32: String]
        let deliver: @Sendable (String, [Int16], Int, Int) -> Void
    }

    private let lock = NSLock()
    private var expected: UUID?
    private var target: Sink?
    var active: Bool { lock.lock(); defer { lock.unlock() }; return expected != nil }

    func clear() { expect(nil) }
    func expect(_ token: UUID?) {
        lock.lock(); defer { lock.unlock() }
        expected = token
        target = nil
    }
    func install(_ token: UUID, sink: Sink) {
        lock.lock(); defer { lock.unlock() }
        if token == expected { target = sink }
    }
    func offer(_ user: Int32, _ samples: [Int16], _ channels: Int, _ rate: Int) {
        lock.lock()
        let sink = target
        lock.unlock()
        guard let sink, let name = sink.speakers[user], channels > 0, rate > 0 else { return }
        sink.deliver(name, samples, channels, rate)
    }
}

@MainActor
final class RecapSpeech {
    private struct Turn {
        var name: String
        let rate: Int
        let start = Date()
        var last = Date()
        var pcm = [Float]()
    }

    private var turns: [String: Turn] = [:]
    private var pending: [Turn] = []
    private var recognition: SFSpeechRecognitionTask?
    private var timeout: Task<Void, Never>?
    private var tick: Task<Void, Never>?
    private var current: UUID?
    private var recognizer: SFSpeechRecognizer?
    var result: ((String, String, Date) -> Void)?
    var problem: ((String) -> Void)?
    var busy: Bool { !turns.isEmpty || !pending.isEmpty || current != nil }

    func prepare() async -> Bool {
        guard let device = SFSpeechRecognizer(locale: Locale.current),
              device.supportsOnDeviceRecognition else { return false }
        var auth = SFSpeechRecognizer.authorizationStatus()
        if auth == .notDetermined {
            auth = await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
            }
        }
        guard auth == .authorized, device.isAvailable else { return false }
        recognizer = device
        return true
    }

    func start() {
        tick?.cancel()
        tick = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 400_000_000)
                guard !Task.isCancelled, let self else { return }
                for (name, turn) in self.turns where Date().timeIntervalSince(turn.last) > 0.65 {
                    self.flush(name)
                }
            }
        }
    }

    func ingest(_ name: String, pcm: [Int16], channels: Int, rate: Int) {
        guard rate > 0, channels > 0, pcm.count >= channels else { return }
        if let turn = turns[name], turn.rate != rate { flush(name) }
        if turns[name] == nil {
            guard turns.count < 12 else { problem?("Too many simultaneous speakers. Some speech was skipped."); return }
            turns[name] = Turn(name: name, rate: rate)
        }
        turns[name]?.last = Date()
        var mono = [Float]()
        mono.reserveCapacity(pcm.count / channels)
        for index in stride(from: 0, through: pcm.count - channels, by: channels) {
            let a = Float(pcm[index])
            let b = channels > 1 ? Float(pcm[index + 1]) : a
            mono.append((a + b) / 65536)
        }
        turns[name]?.pcm.append(contentsOf: mono)
        if (turns[name]?.pcm.count ?? 0) >= rate * 10 { flush(name) }
    }

    func finishInput() {
        tick?.cancel()
        flushAll()
    }

    func flushAll() {
        for key in Array(turns.keys) { flush(key) }
    }

    private func flush(_ name: String) {
        guard let turn = turns.removeValue(forKey: name), turn.pcm.count > turn.rate / 8 else { return }
        guard pending.count < 16 else { problem?("Transcription is behind. A segment was skipped."); return }
        pending.append(turn)
        next()
    }

    private func next() {
        guard current == nil, !pending.isEmpty, let recognizer else { return }
        let turn = pending.removeFirst()
        guard let format = AVAudioFormat(standardFormatWithSampleRate: Double(turn.rate), channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(turn.pcm.count)),
              let destination = buffer.floatChannelData?[0] else {
            problem?("Unsupported audio format.")
            next()
            return
        }
        buffer.frameLength = buffer.frameCapacity
        turn.pcm.withUnsafeBufferPointer { destination.update(from: $0.baseAddress!, count: $0.count) }
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = false
        let id = UUID()
        let name = turn.name
        let start = turn.start
        current = id
        recognition = recognizer.recognitionTask(with: request) { [weak self] response, error in
            guard response?.isFinal == true || error != nil else { return }
            let text = response?.bestTranscription.formattedString
            let failure = error?.localizedDescription
            Task { @MainActor in
                guard let self, self.current == id else { return }
                if let text, !text.isEmpty { self.result?(name, text, start) }
                else if let failure { self.problem?(failure) }
                self.finish(id)
            }
        }
        request.append(buffer)
        request.endAudio()
        timeout = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 25_000_000_000)
            guard !Task.isCancelled, let self, self.current == id else { return }
            self.problem?("A speech segment timed out.")
            self.finish(id)
        }
    }

    private func finish(_ id: UUID) {
        guard current == id else { return }
        current = nil
        timeout?.cancel()
        recognition?.cancel()
        recognition = nil
        next()
    }

    func stop() {
        tick?.cancel()
        timeout?.cancel()
        current = nil
        recognition?.cancel()
        recognition = nil
        turns.removeAll()
        pending.removeAll()
    }
}
