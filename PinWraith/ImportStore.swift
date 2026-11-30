import Foundation
import UniformTypeIdentifiers

/// Holds files the system handed this app (Files, share sheet, Open In) until the
/// PWA's same-origin native bridge asks for them. Files stay on device.
final class ImportStore {
    static let shared = ImportStore()
    static let didReceiveFile = Notification.Name("PinWraithImportDidReceiveFile")

    private let folder: URL
    private let lock = NSLock()

    private init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        folder = docs.appendingPathComponent("Imports", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func ingest(url: URL) {
        guard isAllowed(url) else { return }

        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed { url.stopAccessingSecurityScopedResource() }
        }

        do {
            let data = try Data(contentsOf: url)
            let name = sanitizedFileName(url.lastPathComponent)
            let dest = uniqueDestination(for: name)
            try data.write(to: dest, options: .atomic)
            NotificationCenter.default.post(name: Self.didReceiveFile, object: dest)
        } catch {
            NSLog("PinWraith import copy failed: \(error.localizedDescription)")
        }
    }

    func pendingImports() -> [[String: String]] {
        lock.lock()
        defer { lock.unlock() }
        let files = (try? FileManager.default.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: [.contentTypeKey, .fileSizeKey],
            options: [.skipsHiddenFiles]
        )) ?? []
        return files.compactMap { file in
            let ext = file.pathExtension.lowercased()
            let kind: String
            switch ext {
            case "csv", "txt": kind = "ruby-csv"
            case "pdf": kind = "lanetrax-pdf"
            default: kind = "file"
            }
            return [
                "name": file.lastPathComponent,
                "path": file.path,
                "kind": kind
            ]
        }
    }

    func readAndRemove(named name: String) -> (filename: String, mime: String, data: Data)? {
        lock.lock()
        defer { lock.unlock() }
        let safe = sanitizedFileName(name)
        let file = folder.appendingPathComponent(safe)
        guard FileManager.default.fileExists(atPath: file.path) else { return nil }
        guard let data = try? Data(contentsOf: file) else { return nil }
        try? FileManager.default.removeItem(at: file)
        let ext = file.pathExtension.lowercased()
        let mime = ext == "pdf" ? "application/pdf" : "text/csv"
        return (file.lastPathComponent, mime, data)
    }

    private func isAllowed(_ url: URL) -> Bool {
        let ext = url.pathExtension.lowercased()
        if ["csv", "txt", "pdf"].contains(ext) { return true }
        if let type = try? url.resourceValues(forKeys: [.contentTypeKey]).contentType {
            if type.conforms(to: .commaSeparatedText) || type.conforms(to: .pdf) || type.conforms(to: .plainText) {
                return true
            }
        }
        return false
    }

    private func sanitizedFileName(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = (trimmed.isEmpty ? "import" : trimmed) as NSString
        let name = base.lastPathComponent
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: ".-_"))
        let cleaned = name.unicodeScalars.map { allowed.contains($0) ? Character($0) : "_" }
        return String(cleaned)
    }

    private func uniqueDestination(for name: String) -> URL {
        var dest = folder.appendingPathComponent(name)
        var i = 1
        let stem = URL(fileURLWithPath: name).deletingPathExtension().lastPathComponent
        let ext = URL(fileURLWithPath: name).pathExtension
        while FileManager.default.fileExists(atPath: dest.path) {
            let next = ext.isEmpty ? "\(stem)-\(i)" : "\(stem)-\(i).\(ext)"
            dest = folder.appendingPathComponent(next)
            i += 1
        }
        return dest
    }
}
