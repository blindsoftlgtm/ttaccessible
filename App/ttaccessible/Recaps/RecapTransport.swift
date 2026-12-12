import Foundation

nonisolated struct RecapRoom: Hashable, Codable {
    let server: UUID
    let channel: Int32
    let user: Int32
}

nonisolated struct RecapModes: OptionSet {
    let rawValue: Int
    static let chat = Self(rawValue: 1)
    static let voice = Self(rawValue: 2)

    var label: String {
        if self == [.chat, .voice] { return "channel chat summaries and voice transcription" }
        return contains(.voice) ? "voice transcription" : "channel chat summaries"
    }

    func notice(name: String, stopping: Bool) -> String {
        let safe = name.components(separatedBy: .newlines).joined(separator: " ").prefix(48)
        return "[Recaps] \(safe) \(stopping ? "stopped" : "is using") \(label)."
    }
}

nonisolated struct RecapDelivery {
    let room: RecapRoom
    var pending: Set<Int32>
    let completion: @MainActor (Bool) -> Void

    // nil means keep waiting. Replies for unrelated SDK commands do not count.
    mutating func reply(id: Int32, accepted: Bool, current: RecapRoom?) -> Bool? {
        guard pending.remove(id) != nil else { return nil }
        guard accepted, current == room else { return false }
        return pending.isEmpty ? true : nil
    }
}

// These methods run only on the controller's serial SDK queue. Enqueuing a
// command is not an acknowledgement. Wait for every part, including long posts.
extension TeamTalkConnectionController {
    func sendRecap(_ text: String, room: RecapRoom, voice: Bool,
                   completion: @escaping @MainActor (Bool) -> Void) {
        queue.async { [weak self] in
            guard let self, let instance = self.instance, self.recapRoomLocked(instance) == room,
                  !text.isEmpty, text.utf8.count <= 12000,
                  !text.utf8.contains(0), text.allSatisfy({ $0.utf8.count < Int(TT_STRLEN) }),
                  !voice || self.recapVoiceAllowedLocked(instance) else {
                DispatchQueue.main.async { completion(false) }
                return
            }
            let base = self.makeOutgoingChannelTextMessage(channelID: room.channel, fromUserID: room.user)
            let parts = self.buildTextMessages(from: base, content: text)
            var ids = Set<Int32>()
            for var part in parts {
                let id = TT_DoTextMessage(instance, &part)
                guard id > 0 else { break }
                ids.insert(id)
            }
            guard !ids.isEmpty, ids.count == parts.count else {
                DispatchQueue.main.async { completion(false) }
                return
            }
            let key = UUID()
            self.recapDeliveries[key] = RecapDelivery(room: room, pending: ids, completion: completion)
            self.queue.asyncAfter(deadline: .now() + 15) { [weak self] in
                self?.finishRecapDeliveryLocked(key, success: false)
            }
        }
    }

    func recapRoomLocked(_ instance: UnsafeMutableRawPointer) -> RecapRoom? {
        guard let server = connectedRecord?.id else { return nil }
        let channel = TT_GetMyChannelID(instance)
        guard channel > 0 else { return nil }
        return RecapRoom(server: server, channel: channel, user: TT_GetMyUserID(instance))
    }

    func recapVoiceAllowedLocked(_ instance: UnsafeMutableRawPointer) -> Bool {
        var channel = Channel()
        guard TT_GetChannel(instance, TT_GetMyChannelID(instance), &channel) != 0 else { return false }
        return channel.uChannelType & UInt32(CHANNEL_NO_RECORDING.rawValue) == 0
    }

    func finishRecapDeliveryLocked(_ key: UUID, success: Bool) {
        guard let delivery = recapDeliveries.removeValue(forKey: key) else { return }
        DispatchQueue.main.async { delivery.completion(success) }
    }

    func resetRecapsLocked() {
        audioBlockPump.recapInput.clear()
        for key in Array(recapDeliveries.keys) { finishRecapDeliveryLocked(key, success: false) }
        DispatchQueue.main.async { RecapStore.shared.leave() }
    }

    func recapEventLocked(_ message: TTMessage, instance: UnsafeMutableRawPointer) {
        switch message.nClientEvent {
        case CLIENTEVENT_CMD_SUCCESS, CLIENTEVENT_CMD_ERROR:
            guard let key = recapDeliveries.first(where: { $0.value.pending.contains(message.nSource) })?.key,
                  var delivery = recapDeliveries[key] else { return }
            if let ok = delivery.reply(id: message.nSource,
                                        accepted: message.nClientEvent == CLIENTEVENT_CMD_SUCCESS,
                                        current: recapRoomLocked(instance)) {
                finishRecapDeliveryLocked(key, success: ok)
            } else { recapDeliveries[key] = delivery }
        case CLIENTEVENT_CMD_USER_LEFT:
            if message.user.nUserID == TT_GetMyUserID(instance) { resetRecapsLocked() }
        case CLIENTEVENT_CMD_USER_JOINED:
            guard message.user.nChannelID == TT_GetMyChannelID(instance),
                  message.user.nUserID != TT_GetMyUserID(instance) else { return }
            audioBlockPump.recapInput.clear()
            DispatchQueue.main.async { RecapStore.shared.newListener() }
        case CLIENTEVENT_CMD_CHANNEL_UPDATE, CLIENTEVENT_CMD_USER_UPDATE:
            if audioBlockPump.recapInput.active && !recapVoiceAllowedLocked(instance) {
                audioBlockPump.recapInput.clear()
                DispatchQueue.main.async { RecapStore.shared.voiceRestricted() }
            }
        default: break
        }
    }

    func enableRecapVoice(room: RecapRoom, token: UUID, input: @escaping @Sendable (String, [Int16], Int, Int) -> Void) {
        queue.async { [weak self] in
            guard let self, let instance = self.instance, self.recapRoomLocked(instance) == room,
                  self.recapVoiceAllowedLocked(instance) else {
                DispatchQueue.main.async { RecapStore.shared.voiceRestricted() }
                return
            }
            // Resolve the current roster on the SDK queue after the notice,
            // even if the UI has not received its next coalesced snapshot.
            var names = [Int32: String]()
            for user in self.channelUsersLocked(instance: instance, channelID: room.channel) {
                let id = user.nUserID
                if id == room.user { names[0] = self.displayName(for: user) }
                else { names[id] = self.displayName(for: user) + " (#\(id))" }
            }
            self.audioBlockPump.recapInput.install(token, sink: .init(speakers: names, deliver: input))
        }
    }
}
