import XCTest
@testable import ttaccessible

@MainActor
final class RecapTests: XCTestCase {
    func testNoticeSeparatesModesAndRemovesNewlines() {
        XCTAssertEqual(RecapModes.chat.notice(name: "A\nB", stopping: false), "[Recaps] A B is using channel chat summaries.")
        XCTAssertTrue(RecapModes.voice.notice(name: "Jo", stopping: true).contains("stopped voice transcription"))
        let both: RecapModes = [.voice, .chat]
        XCTAssertTrue(both.label.contains("chat"))
        XCTAssertTrue(both.label.contains("voice"))
    }

    func testVoiceRequiresCurrentTokenAndKnownSpeaker() {
        let input = RecapAudioInput()
        let token = UUID()
        let received = expectation(description: "Only the current speaker")
        received.assertForOverFulfill = true
        let sink = RecapAudioInput.Sink(speakers: [2: "Joe"]) { name, _, _, _ in
            XCTAssertEqual(name, "Joe")
            received.fulfill()
        }
        input.expect(token)
        input.install(UUID(), sink: sink)
        input.offer(2, [100], 1, 48000)
        input.install(token, sink: sink)
        input.offer(3, [100], 1, 48000)
        input.offer(2, [100], 1, 48000)
        input.clear()
        input.install(token, sink: sink)
        input.offer(2, [100], 1, 48000)
        wait(for: [received], timeout: 1)
    }

    func testArchiveDoesNotStoreRawTranscript() throws {
        let room = RecapRoom(server: UUID(), channel: 1, user: 2)
        let entry = SavedRecap(room: room, title: "Example", summary: "Tea", notes: "Private")
        let data = try JSONEncoder().encode(entry)
        let decoded = try JSONDecoder().decode(SavedRecap.self, from: data)
        XCTAssertEqual(decoded.notes, "Private")
        XCTAssertEqual(decoded.room, room)
        XCTAssertFalse(String(decoding: data, as: UTF8.self).contains("transcript"))
    }

    func testLongUnicodeConversation() {
        let text = String(repeating: "🎤 mañana ", count: 900)
        let parts = RecapIntelligence.chunks(text)
        XCTAssertTrue(parts.allSatisfy { $0.utf8.count <= 2100 })
        XCTAssertEqual(parts.joined(), text)
    }

    func testRequireEveryNoticePartAndIgnoreUnrelatedCommands() {
        let room = RecapRoom(server: UUID(), channel: 42, user: 3)
        var notice = RecapDelivery(room: room, pending: [8, 9]) { _ in }
        XCTAssertNil(notice.reply(id: 77, accepted: true, current: room))
        XCTAssertNil(notice.reply(id: 9, accepted: true, current: room))
        XCTAssertNil(notice.reply(id: 9, accepted: true, current: room))
        XCTAssertEqual(notice.reply(id: 8, accepted: true, current: room), true)
    }

    func testRefusedNoticeOrSwitchCannotStartCapture() {
        let room = RecapRoom(server: UUID(), channel: 42, user: 3)
        let other = RecapRoom(server: room.server, channel: 21, user: 3)
        let reconnect = RecapRoom(server: room.server, channel: 42, user: 7)
        let unrelated = RecapRoom(server: UUID(), channel: 42, user: 3)
        for changed in [other, reconnect, unrelated, nil] {
            var pending = RecapDelivery(room: room, pending: [1]) { _ in }
            XCTAssertEqual(pending.reply(id: 1, accepted: true, current: changed), false)
        }
        var rejected = RecapDelivery(room: room, pending: [1,2]) { _ in }
        XCTAssertEqual(rejected.reply(id: 1, accepted: false, current: room), false)
    }

    func testAppDeclaresVenturaAsMinimum() {
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "LSMinimumSystemVersion") as? String, "13.0")
    }

    func testRecapWindowBuilds() {
        let controller = makeRecapWindow()
        XCTAssertEqual(controller.window?.title, "Conversation Recaps")
        XCTAssertNotNil(controller.window?.contentView)
        controller.close()
    }

    func testSavedHistoryIsProfileLocalAndDeletable() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("history.json")
        let room = RecapRoom(server: UUID(), channel: 1, user: 2)
        let item = SavedRecap(room: room, title: "A", summary: "Test recap", notes: "My notes")
        try JSONEncoder().encode([item]).write(to: file)
        let store = RecapStore(file: file)
        XCTAssertTrue(RecapStore(file: folder.appendingPathComponent("other.json")).saved.isEmpty)
        store.selectArchive(item.id)
        XCTAssertEqual(store.displayed, "Test recap")
        XCTAssertFalse(store.canShare)
        store.deleteSaved()
        XCTAssertTrue(RecapStore(file: file).saved.isEmpty)
    }

    func testOnDeviceRecap() async throws {
        if let reason = RecapIntelligence.unavailable { throw XCTSkip(reason) }
        let answer = try await RecapIntelligence.respond(source: "Alex: We agreed to visit Bristol. Sam: Yes, I will book our train to Bristol.",
            question: "", previous: "")
        XCTAssertTrue(answer.localizedCaseInsensitiveContains("Bristol"))
    }

    func testOnDeviceQuestion() async throws {
        if let reason = RecapIntelligence.unavailable { throw XCTSkip(reason) }
        let answer = try await RecapIntelligence.respond(source: "Alex: I chose purple for the bicycle. Sam: Agreed.",
            question: "In English, what colour did Alex choose?", previous: "")
        XCTAssertTrue(answer.lowercased().contains("purple"))
    }
}
