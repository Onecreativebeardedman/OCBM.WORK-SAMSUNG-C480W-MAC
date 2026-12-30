// Scanning, file export and printer setup. No user interface in this file.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let isGerman = Locale.preferredLanguages.first?.hasPrefix("de") ?? false
func tr(_ de: String, _ en: String) -> String { isGerman ? de : en }

struct AppError: LocalizedError {
    let text: String
    var errorDescription: String? { text }
}

enum Source: String, CaseIterable { case flatbed = "Flatbed", feeder = "ADF" }
enum ColorMode: String, CaseIterable { case color = "Color", gray = "Gray" }
enum FileFormat: String, CaseIterable { case pdf, jpg }

struct ScanJob {
    var source: Source = .flatbed
    var mode: ColorMode = .color
    var dpi = 300
    var format: FileFormat = .pdf
    var host = ""  // empty = USB
    var folder: URL
}

/// Accepts only host names and IPv4 addresses, because the value ends up in a configuration file.
func validHost(_ text: String) -> String? {
    let host = text.trimmingCharacters(in: .whitespacesAndNewlines)
    let ok = host.range(of: "^[A-Za-z0-9]([A-Za-z0-9.-]{0,251}[A-Za-z0-9])?$", options: .regularExpression) != nil
    return ok ? host : nil
}

func saneConfig(host: String, usbConfig: String) throws -> String {
    if host.isEmpty { return usbConfig }
    guard let valid = validHost(host) else {
        throw AppError(text: tr("Die Adresse des Druckers ist ungültig.", "The printer address is not valid."))
    }
    return "tcp \(valid) 9400\n"
}

/// The scanner delivers slightly more than requested, so every page is cut to A4.
func a4Rect(width: Int, height: Int, dpi: Int) -> CGRect {
    let w = Int((210.0 / 25.4 * Double(dpi)).rounded()), h = Int((297.0 / 25.4 * Double(dpi)).rounded())
    return CGRect(x: 0, y: 0, width: min(width, w), height: min(height, h))
}

func jpegData(_ image: CGImage, dpi: Int) throws -> Data {
    let data = NSMutableData()
    guard let out = CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil) else {
        throw AppError(text: "JPEG")
    }
    CGImageDestinationAddImage(out, image, [
        kCGImageDestinationLossyCompressionQuality: 0.85,
        kCGImagePropertyDPIWidth: dpi, kCGImagePropertyDPIHeight: dpi,
    ] as CFDictionary)
    guard CGImageDestinationFinalize(out) else { throw AppError(text: "JPEG") }
    return data as Data
}

func pdfData(_ pages: [Data], dpi: Int) throws -> Data {
    let data = NSMutableData()
    guard let consumer = CGDataConsumer(data: data), let pdf = CGContext(consumer: consumer, mediaBox: nil, nil) else {
        throw AppError(text: "PDF")
    }
    for page in pages {
        guard let source = CGImageSourceCreateWithData(page as CFData, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { throw AppError(text: "PDF") }
        var box = CGRect(x: 0, y: 0, width: Double(image.width) * 72 / Double(dpi),
                         height: Double(image.height) * 72 / Double(dpi))
        pdf.beginPage(mediaBox: &box)
        pdf.draw(image, in: box)
        pdf.endPage()
    }
    pdf.closePDF()
    return data as Data
}

struct RunResult { let status: Int32, out: String, err: String }

final class Tool: @unchecked Sendable {
    private let lock = NSLock()
    private var current: Process?
    private var cancelled = false

    func cancel() {
        lock.lock(); defer { lock.unlock() }
        cancelled = true
        current?.terminate()
    }

    var isCancelled: Bool { lock.lock(); defer { lock.unlock() }; return cancelled }

    func run(_ program: String, _ arguments: [String], env: [String: String] = [:], limit: Double) throws -> RunResult {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let outURL = base.appendingPathExtension("out"), errURL = base.appendingPathExtension("err")
        for url in [outURL, errURL] { _ = FileManager.default.createFile(atPath: url.path, contents: nil) }
        defer { for url in [outURL, errURL] { try? FileManager.default.removeItem(at: url) } }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: program)
        process.arguments = arguments
        process.environment = ProcessInfo.processInfo.environment.merging(env) { $1 }
        process.standardOutput = try FileHandle(forWritingTo: outURL)
        process.standardError = try FileHandle(forWritingTo: errURL)
        lock.lock()
        if cancelled { lock.unlock(); throw CancellationError() }
        do { try process.run() } catch { lock.unlock(); throw error }
        current = process
        lock.unlock()
        var timedOut = false
        let end = Date().addingTimeInterval(limit)
        while process.isRunning {
            if Date() > end { timedOut = true; process.terminate(); break }
            Thread.sleep(forTimeInterval: 0.1)
        }
        if timedOut {
            Thread.sleep(forTimeInterval: 3)
            if process.isRunning { kill(process.processIdentifier, SIGKILL) }
        }
        process.waitUntilExit()
        lock.lock(); current = nil; lock.unlock()
        if isCancelled { throw CancellationError() }
        if timedOut {
            throw AppError(text: tr("Das Gerät antwortet nicht. Bitte aus- und wieder einschalten.",
                                    "The device does not respond. Please switch it off and on again."))
        }
        func read(_ url: URL) -> String { String(decoding: (try? Data(contentsOf: url)) ?? Data(), as: UTF8.self) }
        return RunResult(status: process.terminationStatus, out: read(outURL), err: read(errURL))
    }
}

func scan(_ job: ScanJob, tool: Tool, progress: @escaping (Int) -> Void = { _ in }) throws -> [URL] {
    guard let program = Bundle.main.url(forResource: "scanimage", withExtension: nil, subdirectory: "sane"),
          let usb = Bundle.main.url(forResource: "xerox_mfp", withExtension: "conf", subdirectory: "sane") else {
        throw AppError(text: tr("Die App ist unvollständig. Bitte neu installieren.", "The app is incomplete. Please reinstall."))
    }
    let files = FileManager.default
    let work = files.temporaryDirectory.appendingPathComponent("c480w-" + UUID().uuidString)
    try files.createDirectory(at: work, withIntermediateDirectories: true)
    defer { try? files.removeItem(at: work) }
    try "xerox_mfp\n".write(to: work.appendingPathComponent("dll.conf"), atomically: true, encoding: .utf8)
    try saneConfig(host: job.host, usbConfig: String(contentsOf: usb, encoding: .utf8))
        .write(to: work.appendingPathComponent("xerox_mfp.conf"), atomically: true, encoding: .utf8)
    let env = ["SANE_CONFIG_DIR": work.path]

    let list = try tool.run(program.path, ["-f", "%d%n"], env: env, limit: 90)
    guard let device = list.out.split(separator: "\n").map(String.init).first(where: { $0.hasPrefix("xerox_mfp:") }) else {
        throw AppError(text: job.host.isEmpty
            ? tr("Kein Scanner gefunden. Ist er eingeschaltet und per USB verbunden?",
                 "No scanner found. Is it switched on and connected by USB?")
            : tr("Kein Scanner unter dieser Adresse. Sind Mac und Drucker im selben WLAN?",
                 "No scanner at this address. Are the Mac and the printer on the same Wi-Fi?"))
    }
    // JPEG transfer is required: uncompressed colour scans crash the printer firmware.
    var arguments = ["-d", device, "--source", job.source.rawValue, "--mode", job.mode.rawValue,
                     "--resolution", String(job.dpi), "-x", "210", "-y", "297",
                     "--jpeg=yes", "--format=tiff", "--batch=\(work.path)/page%04d.tif"]
    if job.source == .flatbed { arguments.append("--batch-count=1") }

    func pages() -> [URL] {
        ((try? files.contentsOfDirectory(at: work, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension == "tif" }.sorted { $0.lastPathComponent < $1.lastPathComponent }
    }
    let timer = DispatchSource.makeTimerSource(queue: .global())
    timer.schedule(deadline: .now(), repeating: 1)
    timer.setEventHandler { progress(pages().count) }
    timer.resume()
    defer { timer.cancel() }
    let result = try tool.run(program.path, arguments, env: env, limit: job.source == .flatbed ? 600 : 3600)
    let found = pages()
    // Status 7 means "feeder empty", which is normal after the last page.
    if found.isEmpty, result.status == 7 || result.err.lowercased().contains("out of documents") {
        throw AppError(text: tr("Im Einzug liegt kein Papier.", "There is no paper in the feeder."))
    }
    guard !found.isEmpty, [0, 7].contains(result.status) else {
        let detail = result.err.split(separator: "\n").last.map(String.init) ?? ""
        throw AppError(text: tr("Der Scan ist fehlgeschlagen. ", "The scan failed. ") + detail)
    }
    let images: [Data] = try found.map { url in
        try autoreleasepool {
            guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
                  let full = CGImageSourceCreateImageAtIndex(source, 0, nil),
                  let page = full.cropping(to: a4Rect(width: full.width, height: full.height, dpi: job.dpi)) else {
                throw AppError(text: tr("Der Scan ist unvollständig.", "The scan is incomplete."))
            }
            return try jpegData(page, dpi: job.dpi)
        }
    }
    try files.createDirectory(at: job.folder, withIntermediateDirectories: true)
    let stamp = DateFormatter()
    stamp.locale = Locale(identifier: "en_US_POSIX")
    stamp.dateFormat = "yyyy-MM-dd_HH-mm-ss"
    let name = "Scan_" + stamp.string(from: Date())
    if job.format == .pdf {
        let url = job.folder.appendingPathComponent(name + ".pdf")
        try pdfData(images, dpi: job.dpi).write(to: url, options: .withoutOverwriting)
        return [url]
    }
    return try images.enumerated().map { index, data in
        let url = job.folder.appendingPathComponent(String(format: "%@_%02d.jpg", name, index + 1))
        try data.write(to: url, options: .withoutOverwriting)
        return url
    }
}

func printerURI(fromDeviceList text: String) -> String? {
    text.split(whereSeparator: \.isWhitespace).map(String.init).first { $0.hasPrefix("usb://Samsung/C48x") }
}

/// Adds the colour printer. Returns the queue name.
func setUpPrinter(host: String, tool: Tool) throws -> String {
    guard let ppd = Bundle.main.url(forResource: "Samsung_C480W", withExtension: "ppd") else { throw AppError(text: "PPD") }
    let uri: String, queue: String, label: String
    if host.isEmpty {
        let list = try tool.run("/usr/sbin/lpinfo", ["-v"], limit: 60)
        guard let found = printerURI(fromDeviceList: list.out) else {
            throw AppError(text: tr("Kein Drucker gefunden. Ist er eingeschaltet und per USB verbunden?",
                                    "No printer found. Is it switched on and connected by USB?"))
        }
        (uri, queue, label) = (found, "Samsung_C480W_USB", "Samsung C480W (USB)")
    } else {
        guard let valid = validHost(host) else {
            throw AppError(text: tr("Die Adresse des Druckers ist ungültig.", "The printer address is not valid."))
        }
        (uri, queue, label) = ("socket://\(valid):9100", "Samsung_C480W_WLAN", "Samsung C480W (WLAN)")
    }
    let result = try tool.run("/usr/sbin/lpadmin", ["-p", queue, "-E", "-v", uri, "-P", ppd.path, "-D", label,
                                                    "-o", "printer-is-shared=false"], limit: 60)
    guard result.status == 0 else {
        throw AppError(text: tr("Der Drucker konnte nicht eingerichtet werden. ", "The printer could not be added. ") + result.err)
    }
    return queue
}
