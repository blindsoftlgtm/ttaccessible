import AppKit
import SwiftUI

@MainActor
func makeRecapWindow() -> NSWindowController {
    let frame = NSRect(x: 0, y: 0, width: 800, height: 700)
    let window = NSWindow(contentRect: frame, styleMask: [.titled, .closable, .resizable, .miniaturizable],
                          backing: .buffered, defer: false)
    let view = NSHostingView(rootView: RecapView().frame(minWidth: 590, minHeight: 500))
    view.frame = frame
    window.contentView = view
    window.title = "Conversation Recaps"
    window.contentMinSize = NSSize(width: 590, height: 500)
    window.isReleasedWhenClosed = false
    window.center()
    window.setFrameAutosaveName("ConversationRecaps")
    return NSWindowController(window: window)
}

private struct RecapView: View {
    @ObservedObject var store = RecapStore.shared
    @ObservedObject private var mic = RecapStore.shared.dictation
    @State private var deleting = false
    @State private var posting = false
    @State private var confirmedRoom: RecapRoom?
    @State private var tab = 0
    @FocusState private var asking: Bool
    private let voices = MacOSTextToSpeechAnnouncementService.availableVoices()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Conversation Recaps").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    Text(store.title).foregroundStyle(.secondary)
                }
                Spacer()
                if store.starting || !store.active.isEmpty {
                    Button(store.starting ? "Cancel start" : "Stop recaps") { store.stop() }
                }
            }
            Text(store.status).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
            if !store.voiceWarning.isEmpty { Text(store.voiceWarning).foregroundColor(.orange) }
            if let issue = RecapIntelligence.unavailable { Text(issue).foregroundStyle(.secondary) }
            capture
            Divider()
            Picker("View", selection: Binding(get: { store.archiveID }, set: store.selectArchive)) {
                Text("Current channel").tag(UUID?.none)
                ForEach(store.saved) { item in
                    Text(item.title + " · " + item.created.formatted()).tag(Optional(item.id))
                }
            }
            TabView(selection: $tab) {
                recap.tabItem { Text("Recap") }.tag(0)
                if store.archived == nil {
                    sources.tabItem { Text("Conversation (\(store.lines.count))") }.tag(1)
                }
                questions.tabItem { Text("Ask about this recap") }.tag(2)
                if store.archived == nil {
                    share.tabItem { Text("Share") }.tag(3)
                }
            }.onChange(of: store.archiveID) { _ in tab = 0 }
            HStack {
                Picker("Reading voice", selection: $store.selectedVoice) {
                    Text("System voice").tag("")
                    ForEach(voices.compactMap { $0.id == nil ? nil : $0 }) { option in
                        Text(option.displayName).tag(option.id ?? "")
                    }
                }
                Button("Read aloud") { store.read(tab == 2 ? store.answers : store.displayed) }
                    .disabled((tab == 2 ? store.answers : store.displayed).isEmpty)
                Button("Stop reading") { store.stopReading() }
            }
            if store.working {
                HStack { ProgressView().controlSize(.small); Button("Cancel generation") { store.cancel() } }
            }
        }
        .padding(18)
        .onChange(of: tab) { _ in mic.cancel() }
        .onChange(of: store.room) { _ in posting = false; confirmedRoom = nil }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in
            if mic.phase == .listening { mic.cancel() }
        }
        .onChange(of: mic.hint) { hint in
            guard !hint.isEmpty, let window = NSApp.keyWindow else { return }
            NSAccessibility.post(element: window, notification: .announcementRequested,
                userInfo: [.announcement: hint, .priority: NSAccessibilityPriorityLevel.high.rawValue])
        }
        .onChange(of: store.status) { message in
            guard let window = NSApp.keyWindow, window.title == "Conversation Recaps" else { return }
            NSAccessibility.post(element: window, notification: .announcementRequested,
                userInfo: [.announcement: message, .priority: NSAccessibilityPriorityLevel.medium.rawValue])
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.willCloseNotification)) { event in
            if (event.object as? NSWindow)?.title == "Conversation Recaps" {
                mic.cancel()
                store.stopReading()
            }
        }
        .alert("Delete this saved recap and its notes?", isPresented: $deleting) {
            Button("Delete", role: .destructive) { store.deleteSaved() }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Post this text to \(store.title)?", isPresented: $posting) {
            Button("Post to channel") { if confirmedRoom == store.room { store.post() } }
            Button("Cancel", role: .cancel) {}
        } message: { Text(store.draft) }
    }

    private var capture: some View {
        VStack(alignment: .leading, spacing: 7) {
            if store.active.isEmpty && !store.starting {
                HStack {
                    Toggle("Chat since joining", isOn: $store.chat)
                    Toggle("Voice from now", isOn: $store.voice)
                    Spacer()
                    Button("Notify channel and start") { store.start() }
                        .disabled(!store.canStart || RecapIntelligence.unavailable != nil)
                }
                Text("Get everyone’s consent first. Starting posts your name and selected modes to the channel. New arrivals trigger another notice. Speech is processed on this Mac.")
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            } else {
                Text(store.starting ? "Waiting for approval" : "On · " + store.active.label)
                    .font(.headline)
                Text("Closing this window keeps recaps running. Stop here before leaving the channel.")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var recap: some View {
        VStack(alignment: .leading) {
            ScrollView {
                Text(store.displayed.isEmpty ? "Start recaps, then choose Summarise. Select specific messages in Conversation to focus the recap." : store.displayed)
                    .textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
            }.frame(maxHeight: .infinity)
            if let item = store.archived {
                Text(item.notes.isEmpty ? "No private notes" : item.notes).textSelection(.enabled)
                Button("Delete saved recap…") { deleting = true }
            } else {
                HStack {
                    Button(store.focus.isEmpty ? "Summarise conversation" : "Summarise selection") { store.generate(ask: false) }
                        .disabled(store.working || store.starting || (store.lines.isEmpty && store.active.isEmpty))
                    Button("Save recap and notes") { store.save() }.disabled(store.summary.isEmpty)
                    Spacer()
                    Button("Prepare channel post") { store.draft = store.summary; tab = 3 }.disabled(!store.canShare)
                }
                Text("Private notes").font(.headline)
                TextEditor(text: $store.notes).accessibilityLabel("Private notes").frame(height: 60)
                Text("Save keeps the recap and notes locally in this profile. Raw audio and transcripts aren’t saved. Questions are saved only if added to notes.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }.padding(12)
    }

    private var sources: some View {
        VStack(alignment: .leading) {
            Text("Select messages for a focused recap or question. Leaving everything unchecked uses the full conversation.")
            List(store.lines.sorted { $0.time < $1.time }) { line in
                Toggle(line.rendered, isOn: Binding(get: { store.focus.contains(line.id) }, set: { on in
                    if on { store.focus.insert(line.id) } else { store.focus.remove(line.id) }
                }))
            }
            HStack {
                Button("Clear selection") { store.focus.removeAll() }
                Button("Ask about selection") { tab = 2; asking = true }.disabled(store.focus.isEmpty)
                Spacer()
                Text("\(store.focus.count) selected")
            }
        }.padding(12)
    }

    private var questions: some View {
        VStack(alignment: .leading) {
            Text(store.archived != nil ? "Ask about this saved summary. Original messages aren’t stored here." :
                    (store.focus.isEmpty ? "Ask about the channel conversation." : "Asking about \(store.focus.count) selected messages."))
            ScrollView { Text(store.answers).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading) }
                .frame(maxHeight: .infinity)
            Text(mic.hint.isEmpty ? "Type a question or mute TeamTalk and choose Speak question. Review the text before asking." : mic.hint)
                .font(.callout)
            TextEditor(text: $store.question).focused($asking).accessibilityLabel("Private question").frame(height: 65)
            HStack {
                if mic.phase == .idle {
                    Button("Speak question") {
                        store.stopReading()
                        mic.start(controller: store.controller) { words in
                            store.question += (store.question.isEmpty ? "" : " ") + words
                            asking = true
                        }
                    }.disabled(store.working || store.starting)
                } else {
                    if mic.phase == .listening { Button("Finish speaking") { mic.stop() } }
                    Button("Cancel dictation") { mic.cancel() }
                }
                Button("Ask") { store.generate(ask: true) }
                    .disabled(store.working || store.starting || mic.phase != .idle || store.question.isEmpty)
                if store.archived == nil {
                    Button("Add exchange to notes") { store.notes += "\n" + store.answers }
                        .disabled(store.answers.isEmpty)
                }
            }
        }.padding(12)
    }

    private var share: some View {
        VStack(alignment: .leading) {
            Text("Review what everyone in the channel will receive. Only this text is posted. Questions and notes stay private unless you add them here.")
            Button("Copy recap into preview") { store.draft = store.summary }.disabled(!store.canShare)
            TextEditor(text: $store.draft).accessibilityLabel("Channel post preview").disabled(store.sharing)
            Text("\(store.draft.utf8.count) of 12,000 bytes")
            Button("Review post to \(store.title)…") { confirmedRoom = store.room; posting = true }
                .disabled(!store.canShare || store.draft.isEmpty || store.draft.utf8.count > 12000)
        }.padding(12)
    }
}
