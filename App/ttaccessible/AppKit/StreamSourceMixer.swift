import SwiftUI

extension TeamTalkConnectionController {
    @MainActor func presentStreamMixer() {
        queue.async {
            guard let source = self.deviceStreamSource, let mixer = source.liveMixer else { return }
            let id = source.streamID
            let rows = mixer.levels()
            DispatchQueue.main.async {
                guard !rows.isEmpty else { return }
                let panel = NSAlert()
                panel.messageText = L10n.text("sourceMix.title")
                panel.informativeText = L10n.text("sourceMix.info")
                let view = StreamSourceMixer(names: rows.map { $0.0 }, levels: rows.map { $0.1 }) { index, level in
                    self.queue.async {
                        guard let active = self.deviceStreamSource, active.streamID == id else { return }
                        active.liveMixer?.setLevel(level, at: index)
                    }
                }
                let host = NSHostingView(rootView: view)
                host.frame.size = NSSize(width: 460, height: 190)
                panel.accessoryView = host
                panel.addButton(withTitle: L10n.text("sourceMix.done"))
                panel.runModal()
            }
        }
    }
}

private struct StreamSourceMixer: View {
    let names: [String]
    @State var levels: [StreamMixer.Level]
    let update: (Int, StreamMixer.Level) -> Void
    @State private var index = 0

    private func control(_ key: String, _ path: WritableKeyPath<StreamMixer.Level, Float>,
                         _ range: ClosedRange<Double>, _ description: String) -> some View {
        let row = index
        let title = L10n.text(key)
        return VStack(alignment: .leading) {
            Text(verbatim: title + "  " + description).accessibilityHidden(true)
            Slider(value: Binding(get: { Double(levels[row][keyPath: path] * 100).rounded() },
                                  set: { value in
                levels[row][keyPath: path] = Float(value / 100)
                update(row, levels[row])
            }), in: range, step: 1)
            .accessibilityLabel(Text(verbatim: names[row] + ", " + title))
            .accessibilityValue(Text(verbatim: description))
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker(L10n.text("sourceMix.source"), selection: $index) {
                ForEach(names.indices, id: \.self) { i in
                    Text(verbatim: "\(i+1). \(names[i])").tag(i)
                }
            }
            control("sourceMix.volume", \.gain, 0...200, "\(Int((levels[index].gain * 100).rounded()))%")
            control("sourceMix.pan", \.pan, -100...100, ChannelMixerCoordinator.panDescription(Double(levels[index].pan)))
            Button(L10n.text("sourceMix.reset")) {
                levels[index] = .init()
                update(index, levels[index])
            }
        }.padding(4).frame(width: 460, height: 190)
    }
}
