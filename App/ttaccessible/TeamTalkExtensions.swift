import Combine
import SwiftUI
import UniformTypeIdentifiers
import FoundationModels

nonisolated struct TTX: Codable, Identifiable {
    enum Action: String, Codable { case accounts, bans, properties, recaps, intelligence }
    struct Tool: Codable, Identifiable {
        let title: String
        let action: Action
        let prompt: String?
        var id: String { title }

        func allowed(connected: Bool, admin: Bool, canBan: Bool) -> Bool {
            switch action {
            case .accounts, .properties: return connected && admin
            case .bans: return connected && canBan
            case .recaps, .intelligence: return true
            }
        }
    }
    let format: Int
    let name: String
    let tools: [Tool]
    var id: String { name }

    static func parse(_ data: Data) throws -> TTX {
        func valid(_ s: String, _ limit: Int = 64) -> Bool {
            !s.isEmpty && s.utf8.count <= limit &&
            s == s.trimmingCharacters(in: .whitespacesAndNewlines) &&
            s.unicodeScalars.allSatisfy { !CharacterSet.controlCharacters.contains($0) && !CharacterSet.newlines.contains($0) }
        }
        guard data.count <= 65536, let item = try? JSONDecoder().decode(Self.self, from: data),
              item.format == 1, valid(item.name), (1...20).contains(item.tools.count),
              Set(item.tools.map(\.title)).count == item.tools.count,
              item.tools.allSatisfy({ valid($0.title) && ($0.action == .intelligence
                  ? valid($0.prompt ?? "", 1024) : $0.prompt == nil) })
        else { throw CocoaError(.fileReadCorruptFile) }
        return item
    }
}

@MainActor final class ExtensionLibrary: ObservableObject {
    @Published private(set) var items: [TTX] = []
    private let key = "installedTeamTalkExtensionsV1"
    private var window: NSWindow?
    init() {
        items = (UserDefaults.standard.array(forKey: key) as? [Data] ?? []).compactMap { try? TTX.parse($0) }
    }
    func remove(_ name: String) {
        items.removeAll { $0.name == name }
        save()
    }
    private func save() {
        UserDefaults.standard.set(items.compactMap { try? JSONEncoder().encode($0) }, forKey: key)
    }
    func install() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "ttx") ?? .data]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let file = try FileHandle(forReadingFrom: url)
            defer { try? file.close() }
            review(try TTX.parse(file.read(upToCount: 65537) ?? Data()))
        } catch { NSAlert(error: error).runModal() }
    }
    func fromNetwork(source: Bool) {
        let alert = NSAlert()
        alert.messageText = L10n.text(source ? "ttx.source" : "ttx.link")
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 430, height: 26))
        field.stringValue = source ? "https://github.com/blindsoftlgtm/TTAccessible-Extensions" : ""
        field.setAccessibilityLabel(alert.messageText)
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        alert.addButton(withTitle: L10n.text("ttx.fetch"))
        alert.addButton(withTitle: L10n.text("ttx.cancel"))
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let address = field.stringValue
        Task {
            do {
                let url = try TTX.address(address, source: source)
                let session = URLSession(configuration: .ephemeral)
                defer { session.invalidateAndCancel() }
                let (bytes, response) = try await session.bytes(from: url)
                guard response.url?.scheme == "https", (response as? HTTPURLResponse)?.statusCode == 200
                    else { throw URLError(.badServerResponse) }
                var data = Data()
                for try await byte in bytes {
                    guard data.count < 65536 else { throw URLError(.dataLengthExceedsMaximum) }
                    data.append(byte)
                }
                if !source { review(try TTX.parse(data)); return }
                let items = try TTX.catalogue(data)
                let picker = NSPopUpButton(frame: NSRect(x: 0, y: 0, width: 330, height: 30))
                picker.addItems(withTitles: items.map(\.name))
                let choice = NSAlert()
                choice.messageText = L10n.text("ttx.choose")
                choice.accessoryView = picker
                choice.window.initialFirstResponder = picker
                choice.addButton(withTitle: L10n.text("ttx.review"))
                choice.addButton(withTitle: L10n.text("ttx.cancel"))
                if choice.runModal() == .alertFirstButtonReturn, items.indices.contains(picker.indexOfSelectedItem) {
                    review(items[picker.indexOfSelectedItem])
                }
            } catch { NSAlert(error: error).runModal() }
        }
    }
    private func review(_ item: TTX) {
            let alert = NSAlert()
            alert.messageText = item.name
            alert.informativeText = item.tools.map { $0.title + " — " + L10n.text("ttx." + $0.action.rawValue) }.joined(separator: "\n")
            alert.addButton(withTitle: L10n.text(items.contains { $0.name == item.name } ? "ttx.replace" : "ttx.install"))
            alert.addButton(withTitle: L10n.text("ttx.cancel"))
            if alert.runModal() == .alertFirstButtonReturn {
                items.removeAll { $0.name == item.name }
                items.append(item)
                save()
            }
    }
    func present(_ tool: TTX.Tool) {
        let w = NSWindow(contentViewController: NSHostingController(rootView: IntelligenceTool(tool: tool)))
        w.isReleasedWhenClosed = false
        w.title = tool.title
        w.center()
        window?.close()
        window = w
        w.makeKeyAndOrderFront(nil)
    }
}

struct ExtensionCommands: Commands {
    let delegate: AppDelegate
    @ObservedObject var state: SavedServersMenuState
    @StateObject private var library = ExtensionLibrary()
    var body: some Commands {
        CommandGroup(after: .appSettings) {
            Menu(L10n.text("ttx.open")) {
                Button(L10n.text("ttx.file")) { library.install() }
                Button(L10n.text("ttx.link")) { library.fromNetwork(source: false) }
                Button(L10n.text("ttx.source")) { library.fromNetwork(source: true) }
            }
        }
        CommandMenu(L10n.text("ttx.menu")) {
            ForEach(library.items) { item in
                Menu(item.name) {
                    ForEach(item.tools) { tool in
                        Button(tool.title + " — " + L10n.text("ttx." + tool.action.rawValue)) {
                            guard allowed(tool) else { return }
                            switch tool.action {
                            case .accounts: delegate.openUserAccounts()
                            case .bans: delegate.openBannedUsers()
                            case .properties: delegate.openServerProperties()
                            case .recaps: delegate.showRecaps()
                            case .intelligence: library.present(tool)
                            }
                        }.disabled(!allowed(tool))
                    }
                    Divider()
                    Button(L10n.text("ttx.remove")) { library.remove(item.name) }
                }
            }
        }
    }
    private func allowed(_ tool: TTX.Tool) -> Bool {
        tool.allowed(connected: state.mode == .connectedServer, admin: state.isAdministrator, canBan: state.canBanUsers)
    }
}

private struct IntelligenceTool: View {
    let tool: TTX.Tool
    @State private var input = ""
    @State private var result = ""
    @State private var busy = false
    var body: some View {
        VStack(alignment: .leading) {
            Text(verbatim: tool.prompt ?? "").textSelection(.enabled)
            if let reason = RecapIntelligence.unavailable {
                Text(verbatim: reason)
            } else {
                TextField(L10n.text("ttx.input"), text: $input, axis: .vertical).lineLimit(3...8)
                Button(L10n.text("ttx.run")) {
                    if #available(macOS 26, *) {
                        busy = true
                        result = ""
                        Task {
                            defer { busy = false }
                            do {
                                let session = LanguageModelSession(instructions: tool.prompt ?? "")
                                result = try await session.respond(to: input).content
                            } catch { result = error.localizedDescription }
                        }
                    }
                }.disabled(busy || input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                if busy { ProgressView() }
                ScrollView { Text(verbatim: result).textSelection(.enabled) }.frame(minHeight: 160)
            }
        }.padding().frame(width: 510)
    }
}

extension TTX {
    nonisolated static func address(_ text: String, source: Bool) throws -> URL {
        guard let url = URL(string: text.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme == "https", url.host?.isEmpty == false, url.user == nil, url.password == nil
        else { throw URLError(.badURL) }
        if !source { return url }
        let parts = url.path.split(separator: "/")
        guard url.host?.lowercased() == "github.com", parts.count == 2,
              parts.allSatisfy({ $0.range(of: "^[a-zA-Z0-9_-][a-zA-Z0-9._-]*$", options: .regularExpression) != nil }),
              let raw = URL(string: "https://raw.githubusercontent.com/\(parts[0])/\(parts[1])/HEAD/extensions.json")
        else { throw URLError(.badURL) }
        return raw
    }

    nonisolated static func catalogue(_ data: Data) throws -> [TTX] {
        guard data.count <= 65536, let entries = try? JSONDecoder().decode([TTX].self, from: data),
              (1...20).contains(entries.count), Set(entries.map(\.name)).count == entries.count
        else { throw CocoaError(.fileReadCorruptFile) }
        return try entries.map { try parse(JSONEncoder().encode($0)) }
    }
}
