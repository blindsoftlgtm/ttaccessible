import AVFoundation
import Combine
import Foundation

@MainActor
final class RecapStore: ObservableObject {
    static let shared = RecapStore()
    weak var controller: TeamTalkConnectionController?
    private var session: ConnectedServerSession?
    @Published private(set) var room: RecapRoom?
    @Published private(set) var title = "No channel"
    @Published private(set) var status = "Join a channel to start a recap."
    @Published private(set) var active: RecapModes = []
    @Published private(set) var starting = false
    @Published private(set) var working = false
    @Published private(set) var sharing = false
    @Published private(set) var lines = [RecapLine]()
    @Published private(set) var saved = [SavedRecap]()
    @Published private(set) var summary = ""
    @Published private(set) var answers = ""
    @Published var question = ""
    @Published var notes = ""
    @Published var draft = ""
    @Published var focus = Set<UUID>()
    @Published var chat = true
    @Published var voice = false
    @Published var selectedVoice = ""
    @Published var archiveID: UUID?
    @Published var voiceWarning = ""
    private var joined = Date()
    private var attempt = UUID()
    private var audioToken = UUID()
    private var generation: Task<Void, Never>?
    private var seen = Set<UUID>()
    private var announced: RecapModes = []
    private var pending: RecapModes = []
    private var noticeInFlight = false
    private var inspectedChatCount = 0
    let dictation = SpokenQuestion()
    private let speech = RecapSpeech()
    private let reader = AVSpeechSynthesizer()
    private let file: URL
    private var archiveReadable = true
    var archived: SavedRecap? { saved.first { $0.id == archiveID } }
    var displayed: String { archived?.summary ?? summary }
    var canStart: Bool { room != nil && !starting && active.isEmpty && (chat || voice) && archived == nil }
    var canShare: Bool { room != nil && archived == nil && !displayed.isEmpty && !sharing && !starting }

    init(file: URL = ProfileContext.current.applicationSupportRoot.appendingPathComponent("ConversationRecaps.json")) {
        self.file = file
        if FileManager.default.fileExists(atPath: file.path) {
            do { saved = try JSONDecoder().decode([SavedRecap].self, from: Data(contentsOf: file)) }
            catch {
                archiveReadable = false
                status = "Saved recaps could not be read. The existing file will be preserved."
            }
        }
    }

    func update(_ next: ConnectedServerSession, controller: TeamTalkConnectionController) {
        self.controller = controller
        guard next.currentChannelID > 0, let me = next.currentUser else {
            if room != nil { leave() }
            return
        }
        let key = RecapRoom(server: next.savedServer.id, channel: next.currentChannelID, user: me.id)
        if room != key {
            leave()
            joined = Date()
            room = key
            title = next.displayName + " / " + (next.currentChannelName ?? "Channel")
            status = "Choose what to recap. Nothing is captured until the server accepts your notice."
        }
        session = next
        if active.contains(.chat) { collectChat() }
    }

    private func collectChat() {
        guard let session, let room else { return }
        let messages = session.channelChatHistory
        if inspectedChatCount > messages.count { inspectedChatCount = 0 }
        defer { inspectedChatCount = messages.count }
        for item in messages.dropFirst(inspectedChatCount) where item.channelID == room.channel && item.receivedAt >= joined {
            guard seen.insert(item.id).inserted, !item.message.hasPrefix("[Recaps] ") else { continue }
            lines.append(RecapLine(id: item.id, time: item.receivedAt, name: item.senderDisplayName,
                                   text: item.message, voice: false))
        }
    }

    func start() {
        guard canStart else { return }
        if let issue = RecapIntelligence.unavailable { status = issue; return }
        voiceWarning = ""
        var modes: RecapModes = []
        if chat { modes.insert(.chat) }
        if voice { modes.insert(.voice) }
        pending = modes
        starting = true
        attempt = UUID()
        let id = attempt
        status = voice ? "Checking on-device speech recognition…" : "Waiting for the server to accept the notice…"
        Task {
            if modes.contains(.voice) {
                let ready = await speech.prepare()
                guard attempt == id else { return }
                guard ready else {
                    stop()
                    status = "On-device speech is unavailable. Check Speech Recognition permission and your Mac’s language."
                    return
                }
            }
            guard id == attempt else { return }
            announce(modes)
        }
    }

    private func announce(_ modes: RecapModes) {
        guard let controller, let room, let session else { stop(); return }
        let id = UUID()
        attempt = id
        pending = modes
        starting = true
        active = []
        noticeInFlight = true
        status = "Paused until the channel notice is confirmed."
        let message = modes.notice(name: session.currentUser?.displayName ?? session.currentNickname, stopping: false)
        controller.sendRecap(message, room: room, voice: modes.contains(.voice)) { [weak self] success in
            guard let self, self.attempt == id, self.room == room else { return }
            self.noticeInFlight = false
            guard success else {
                self.stop()
                self.status = "Recaps are off. The server did not confirm the notice or the channel prohibits recording."
                return
            }
            self.starting = false
            self.active = modes
            self.announced = modes
            self.pending = []
            self.status = "Active · " + modes.label
            if modes.contains(.chat) { self.collectChat() }
            if modes.contains(.voice) { self.startVoice() }
        }
    }

    private func startVoice() {
        guard let room, let controller else { return }
        speech.stop()
        let token = UUID()
        audioToken = token
        speech.result = { [weak self] name, text, time in
            guard let self, self.audioToken == token else { return }
            self.lines.append(RecapLine(id: UUID(), time: time, name: name, text: text, voice: true))
        }
        speech.problem = { [weak self] message in self?.voiceWarning = message }
        speech.start()
        controller.audioBlockPump.recapInput.expect(token)
        controller.enableRecapVoice(room: room, token: token) { [weak self] name, pcm, channels, rate in
            DispatchQueue.main.async {
                guard let self, self.audioToken == token, self.active.contains(.voice) else { return }
                self.speech.ingest(name, pcm: pcm, channels: channels, rate: rate)
            }
        }
    }

    private func endAudio() {
        controller?.audioBlockPump.recapInput.clear()
        audioToken = UUID()
        speech.stop()
    }

    func newListener() {
        let modes = active.isEmpty ? pending : active
        guard !modes.isEmpty, !announced.isEmpty || noticeInFlight else { return }
        endAudio()
        active = []
        attempt = UUID()
        let token = attempt
        starting = true
        pending = modes
        // Coalesce a burst of join events and wait for the roster snapshot.
        Task {
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard self.attempt == token else { return }
            self.announce(modes)
        }
    }

    func voiceRestricted() {
        guard active.contains(.voice) || pending.contains(.voice) else { return }
        stop()
        status = "Stopped. Voice transcription is not allowed in this channel."
    }

    func stopIfRunning() {
        if starting || !active.isEmpty { stop() }
    }

    func stop() {
        dictation.cancel()
        let wasAnnounced = noticeInFlight ? pending : announced
        let current = session
        attempt = UUID()
        let stoppedID = attempt
        // Stop collecting first. Finish only the speech already received.
        controller?.audioBlockPump.recapInput.clear()
        speech.finishInput()
        active = []
        pending = []
        noticeInFlight = false
        announced = []
        starting = false
        status = "Stopped. Save a recap before leaving to keep it."
        if !wasAnnounced.isEmpty, let room, let current {
            let text = wasAnnounced.notice(name: current.currentUser?.displayName ?? current.currentNickname, stopping: true)
            controller?.sendRecap(text, room: room, voice: false) { [weak self] ok in
                if !ok, self?.room == room, self?.attempt == stoppedID {
                    self?.status = "Stopped locally. The stop notice could not be confirmed."
                }
            }
        }
    }

    func leave() {
        dictation.cancel()
        attempt = UUID()
        endAudio()
        active = []
        noticeInFlight = false
        announced = []
        pending = []
        starting = false
        sharing = false
        session = nil
        room = nil
        title = "No channel"
        clearCurrent()
        status = "Join a channel to start a recap."
    }

    private func clearCurrent() {
        cancel()
        stopReading()
        inspectedChatCount = 0
        seen.removeAll()
        lines.removeAll()
        focus.removeAll()
        summary = ""
        question = ""
        answers = ""
        notes = ""
        draft = ""
        voiceWarning = ""
        joined = Date()
    }

    func selectArchive(_ value: UUID?) {
        dictation.cancel()
        cancel()
        stopReading()
        archiveID = value
        answers = ""
        question = ""
        draft = ""
    }

    func cancel() {
        generation?.cancel()
        generation = nil
        working = false
    }

    func generate(ask: Bool) {
        guard !working, !starting else { return }
        let q = ask ? question.trimmingCharacters(in: .whitespacesAndNewlines) : ""
        guard !ask || !q.isEmpty else { status = "Enter a question first."; return }
        guard q.utf8.count <= 1200 else { status = "Please shorten the question."; return }
        let previous = ask ? answers : ""
        let includeChat = active.isEmpty || active.contains(.chat)
        let includeVoice = active.isEmpty || active.contains(.voice)
        let old = archived
        let chosen = focus
        working = true
        status = "Preparing the conversation…"
        generation = Task { [weak self] in
            guard let self else { return }
            defer { if !Task.isCancelled { self.working = false } }
            if old == nil, self.speech.busy {
                self.speech.flushAll()
                let deadline = Date().addingTimeInterval(12)
                while self.speech.busy && Date() < deadline && !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: 150_000_000)
                }
                if self.speech.busy { self.voiceWarning = "Some speech is still processing. Refresh the recap later." }
            }
            guard !Task.isCancelled else { return }
            let source = old?.summary ?? self.lines.filter { line in
                if !chosen.isEmpty { return chosen.contains(line.id) }
                return line.voice ? includeVoice : includeChat
            }
                .sorted { $0.time < $1.time }.map(\.rendered).joined(separator: "\n")
            guard !source.isEmpty else { self.status = "There are no messages or transcribed voices yet."; return }
            self.status = "Working on this Mac…"
            do {
                let response = try await RecapIntelligence.respond(source: source, question: q, previous: previous)
                guard !Task.isCancelled else { return }
                if ask {
                    self.answers += (self.answers.isEmpty ? "" : "\n\n") + q + "\n" + response
                    self.question = ""
                } else {
                    self.summary = response
                    self.answers = ""
                    self.draft = ""
                }
                self.status = "Ready. Check the original conversation before sharing."
            } catch {
                if !Task.isCancelled { self.status = error.localizedDescription }
            }
        }
    }

    private func persist(_ items: [SavedRecap]) throws {
        guard archiveReadable else { throw RecapFailure(reason: "The existing archive could not be read.") }
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(items).write(to: file, options: .atomic)
        saved = items
    }

    func save() {
        guard let room, !summary.isEmpty else { return }
        do {
            try persist([SavedRecap(room: room, title: title, summary: summary, notes: notes)] + saved)
            status = "Saved the recap and notes in this profile."
        } catch { status = error.localizedDescription }
    }

    func deleteSaved() {
        guard let id = archiveID else { return }
        do {
            try persist(saved.filter { $0.id != id })
            selectArchive(nil)
            status = "Deleted the saved recap."
        } catch { status = error.localizedDescription }
    }

    func read(_ text: String) {
        guard dictation.phase == .idle else { return }
        stopReading()
        let utterance = AVSpeechUtterance(string: text)
        if !selectedVoice.isEmpty { utterance.voice = AVSpeechSynthesisVoice(identifier: selectedVoice) }
        reader.speak(utterance)
    }

    func stopReading() { reader.stopSpeaking(at: .immediate) }

    func post() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard canShare, let room, let controller, !text.isEmpty else { return }
        sharing = true
        controller.sendRecap(text, room: room, voice: false) { [weak self] ok in
            guard let self, self.room == room else { return }
            self.sharing = false
            if ok { self.draft = "" }
            self.status = ok ? "Recap posted." : "The full post was not confirmed. Check the channel before retrying."
        }
    }
}
