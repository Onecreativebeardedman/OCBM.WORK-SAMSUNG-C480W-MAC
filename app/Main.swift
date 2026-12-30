import AppKit
import SwiftUI

@main
struct Launcher {
    static func main() {
        let arguments = Array(CommandLine.arguments.dropFirst())
        if ["--scan", "--setup-printer"].contains(arguments.first ?? "") {
            exit(commandLine(arguments))
        }
        ScanApp.main()
    }

    /// --setup-printer [host] | --scan <Flatbed|ADF> <Color|Gray> <dpi> <pdf|jpg> <folder> [host]
    static func commandLine(_ a: [String]) -> Int32 {
        do {
            if a[0] == "--setup-printer" {
                print(try setUpPrinter(host: a.count > 1 ? a[1] : "", tool: Tool()))
                return 0
            }
            guard a.count >= 6, let source = Source(rawValue: a[1]), let mode = ColorMode(rawValue: a[2]),
                  let dpi = Int(a[3]), let format = FileFormat(rawValue: a[4]) else {
                throw AppError(text: "--scan <Flatbed|ADF> <Color|Gray> <dpi> <pdf|jpg> <folder> [host]")
            }
            let job = ScanJob(source: source, mode: mode, dpi: dpi, format: format, host: a.count > 6 ? a[6] : "",
                              folder: URL(fileURLWithPath: a[5]))
            for url in try scan(job, tool: Tool()) { print(url.path) }
            return 0
        } catch {
            FileHandle.standardError.write(Data((error.localizedDescription + "\n").utf8))
            return 1
        }
    }
}

struct ScanApp: App {
    var body: some Scene {
        Window("Samsung C480W", id: "main") { ContentView() }.windowResizability(.contentSize)
    }
}

@MainActor
final class Model: ObservableObject {
    @Published var busy = false
    @Published var message = tr("Bereit", "Ready")
    @Published var failed = false
    @Published var files: [URL] = []
    private var tool = Tool()

    func start(_ text: String, _ work: @escaping @Sendable (Tool) throws -> ([URL], String)) {
        let tool = Tool()
        self.tool = tool
        (busy, failed, files, message) = (true, false, [], text)
        Task.detached {
            let result = Result { try work(tool) }
            await MainActor.run {
                self.busy = false
                switch result {
                case .success(let (files, text)): (self.files, self.message) = (files, text)
                case .failure(let error):
                    self.failed = !(error is CancellationError)
                    self.message = self.failed ? error.localizedDescription : tr("Abgebrochen", "Cancelled")
                }
            }
        }
    }

    func cancel() { tool.cancel() }
}

struct ContentView: View {
    @StateObject private var model = Model()
    @AppStorage("source") private var source = Source.flatbed
    @AppStorage("mode") private var mode = ColorMode.color
    @AppStorage("dpi") private var dpi = 300
    @AppStorage("format") private var format = FileFormat.pdf
    @AppStorage("wifi") private var wifi = false
    @AppStorage("host") private var host = ""
    @AppStorage("folder") private var folder = ""

    private var target: URL {
        folder.isEmpty
            ? FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask)[0].appendingPathComponent("Scans")
            : URL(fileURLWithPath: folder)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Form {
                Picker(tr("Verbindung", "Connection"), selection: $wifi) {
                    Text("USB").tag(false)
                    Text(tr("WLAN (Versuch)", "Wi-Fi (experimental)")).tag(true)
                }
                if wifi { TextField(tr("IP-Adresse", "IP address"), text: $host, prompt: Text(verbatim: "192.168.1.50")) }
                Picker(tr("Vorlage", "Source"), selection: $source) {
                    Text(tr("Glas, eine Seite", "Glass, one page")).tag(Source.flatbed)
                    Text(tr("Einzug, alle Seiten", "Feeder, all pages")).tag(Source.feeder)
                }
                Picker(tr("Farbe", "Colour"), selection: $mode) {
                    Text(tr("Farbe", "Colour")).tag(ColorMode.color)
                    Text(tr("Graustufen", "Greyscale")).tag(ColorMode.gray)
                }
                Picker(tr("Auflösung", "Resolution"), selection: $dpi) {
                    ForEach([150, 200, 300, 600], id: \.self) { Text(verbatim: "\($0) dpi").tag($0) }
                }
                Picker(tr("Format", "Format"), selection: $format) {
                    Text("PDF").tag(FileFormat.pdf)
                    Text("JPG").tag(FileFormat.jpg)
                }
                LabeledContent(tr("Ordner", "Folder")) {
                    Button(target.lastPathComponent, action: chooseFolder).help(target.path)
                }
            }
            .disabled(model.busy)
            HStack {
                if model.busy { ProgressView().controlSize(.small) }
                Text(model.message).foregroundStyle(model.failed ? .red : .secondary)
                    .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
            }
            HStack {
                Button(tr("Drucker einrichten", "Set up printer"), action: setUp)
                    .disabled(model.busy || (wifi && validHost(host) == nil))
                Spacer()
                if !model.files.isEmpty {
                    Button(tr("Im Finder zeigen", "Show in Finder")) {
                        NSWorkspace.shared.activateFileViewerSelecting(model.files)
                    }
                }
                if model.busy {
                    Button(tr("Abbrechen", "Cancel")) { model.cancel() }.keyboardShortcut(.cancelAction)
                } else {
                    Button(tr("Scannen", "Scan"), action: startScan).keyboardShortcut(.defaultAction)
                        .disabled(wifi && validHost(host) == nil)
                }
            }
        }
        .padding(20)
        .frame(width: 440)
    }

    private func startScan() {
        let job = ScanJob(source: source, mode: mode, dpi: dpi, format: format, host: wifi ? host : "", folder: target)
        model.start(tr("Der Scan läuft …", "Scanning …")) { [weak model] tool in
            let files = try scan(job, tool: tool) { count in
                guard job.source == .feeder, count > 0 else { return }
                Task { @MainActor in
                    if model?.busy == true { model?.message = tr("Seite \(count) …", "Page \(count) …") }
                }
            }
            return (files, tr("Gespeichert: ", "Saved: ") + files.map(\.lastPathComponent).joined(separator: ", "))
        }
    }

    private func setUp() {
        let address = wifi ? host : ""
        model.start(tr("Drucker wird eingerichtet …", "Adding the printer …")) { tool in
            let queue = try setUpPrinter(host: address, tool: tool)
            return ([], tr("Eingerichtet: ", "Added: ") + queue)
        }
    }

    private func chooseFolder() {
        let panel = NSOpenPanel()
        (panel.canChooseDirectories, panel.canChooseFiles, panel.canCreateDirectories) = (true, false, true)
        if panel.runModal() == .OK, let url = panel.url { folder = url.path }
    }
}
