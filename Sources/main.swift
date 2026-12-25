import SwiftUI

final class Model: ObservableObject {
    @Published var ports: [Port] = []
    @Published var confirming: String?
    @Published var error: String?
    private var timer: Timer?

    func open() {
        error = nil
        refresh()
        timer = .scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.refresh() }
    }

    func close() {
        timer?.invalidate()
        confirming = nil
    }

    func refresh() {
        DispatchQueue.global(qos: .userInitiated).async {
            let ports = Ports.scan()
            DispatchQueue.main.async { self.ports = ports }
        }
    }

    /// The first click asks, the second one stops the process.
    func stop(_ port: Port) {
        guard confirming == port.id else { return confirming = port.id }
        confirming = nil
        // Scan again, so a reused process number can never stop something else.
        guard Ports.scan().contains(port) else { return refresh() }
        error = kill(port.pid, SIGTERM) == 0 ? nil : "Could not stop \(port.process)."
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.refresh() }
    }
}

struct Panel: View {
    @ObservedObject var model: Model
    @AppStorage("showSystem") private var showSystem = false
    private var shown: [Port] { model.ports.filter { showSystem || !$0.isSystem } }

    var body: some View {
        VStack(spacing: 0) {
            PanelHeader(subtitle: shown.count == 1 ? "1 open port" : "\(shown.count) open ports") {
                Toggle("System", isOn: $showSystem).toggleStyle(.checkbox).font(.caption)
            }
            Divider()
            if let error = model.error { Text(error).font(.caption).foregroundStyle(.orange).padding(10) }
            if shown.isEmpty {
                Text("Nothing is listening").foregroundStyle(.secondary).frame(height: 80)
            } else {
                ScrollView { VStack(spacing: 0) { ForEach(shown) { row($0) } }.padding(6) }
                    .frame(height: min(CGFloat(shown.count) * 44 + 12, 400))
            }
            Divider()
            PanelFooter()
        }
        .frame(width: 340)
    }

    private func row(_ port: Port) -> some View {
        HStack(spacing: 12) {
            Text(verbatim: "\(port.number)").font(.system(.body, design: .monospaced).weight(.semibold))
                .frame(width: 52, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                Text(port.folder.map { ($0 as NSString).lastPathComponent } ?? port.process).lineLimit(1)
                Text(port.process).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            .help(port.folder ?? port.process)
            Spacer()
            Button { NSWorkspace.shared.open(URL(string: "http://localhost:\(port.number)")!) } label: {
                Image(systemName: "safari")
            }
            .buttonStyle(.borderless).help("Open in browser")
            Button(model.confirming == port.id ? "Sure?" : "Stop") { model.stop(port) }
                .controlSize(.small).tint(model.confirming == port.id ? .red : nil)
        }
        .padding(.horizontal, 8).frame(height: 44)
    }
}

let model = Model()
MenuApp(symbol: "network", onOpen: model.open, onClose: model.close, panel: Panel(model: model)).run()
