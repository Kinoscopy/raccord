import Foundation
import Darwin

@main
struct LocalFilesTests {
    static func main() throws {
        let fm = FileManager.default
        let parent = URL(fileURLWithPath: fm.currentDirectoryPath, isDirectory: true)
            .appendingPathComponent(".build", isDirectory: true)
            .appendingPathComponent("Fictif-" + UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: parent, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: parent) }
        let root = parent.appendingPathComponent("Exemple", isDirectory: true)
        func add(_ name: String, _ text: String = "") throws -> URL {
            let url = root.appendingPathComponent(name, isDirectory: false)
            try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(text.utf8).write(to: url)
            return url
        }
        var successes = 0
        func check(_ ok: Bool) {
            precondition(ok, "Contrôle \(successes + 1)")
            successes += 1
        }
        func rejected<T>(_ body: () throws -> T) {
            do { _ = try body(); fatalError("Refus attendu au contrôle \(successes + 1)") }
            catch { check(!error.localizedDescription.contains(parent.path)) }
        }
        let track = try add("Média/Prise 1.wav")
        let ref = try add("Liste.TXT", "Prise 1.wav")
        _ = try add(".masqué/secret")
        let cloud = try add("Library/CloudStorage/Espace/Fichier.txt")
        _ = try add("Library/Mobile Documents/Espace/Film.mov")
        rejected { try LocalFiles.readList(at: cloud) }
        rejected { try LocalFiles.checkedFile("Library/CloudStorage/Espace/Fichier.txt", under: root) }
        _ = try add("Faux.app/Contents/Info.plist")
        _ = try add("Média/.oubli")
        let symbolic = root.appendingPathComponent("Alias.txt", isDirectory: false)
        try fm.createSymbolicLink(at: symbolic, withDestinationURL: ref)
        let bridge = root.appendingPathComponent("Lien", isDirectory: true)
        try fm.createSymbolicLink(at: bridge, withDestinationURL: track.deletingLastPathComponent())
        let tube = root.appendingPathComponent("Tube.txt", isDirectory: false)
        check(mkfifo(tube.path, 0o600) == 0)
        check(try LocalFiles.inventory(at: root) == ["Liste.TXT", "Média/Prise 1.wav"])
        check(try LocalFiles.readList(at: ref) == Data("Prise 1.wav".utf8))
        check(try LocalFiles.checkedFile("Média/Prise 1.wav", under: root).path == track.path)
        rejected { try LocalFiles.readList(at: track) }
        rejected { try LocalFiles.readList(at: symbolic) }
        rejected { try LocalFiles.readList(at: tube) }
        rejected { try LocalFiles.inventory(at: bridge) }
        for path in ["../Liste.TXT", "Alias.txt", "Lien/Prise 1.wav", ".masqué/secret",
                     "Faux.app/Contents/Info.plist", "Média//Prise 1.wav", "Tube.txt",
                     "absent.wav", "/Liste.TXT", "Média", "Média/.oubli"] {
            rejected { try LocalFiles.checkedFile(path, under: root) }
        }
        let nested = try add("Média/Liste.txt")
        rejected { try LocalFiles.readList(at: bridge.appendingPathComponent(nested.lastPathComponent)) }
        try Data(count: 8 * 1024 * 1024 + 1).write(to: ref)
        rejected { try LocalFiles.readList(at: ref) }
        _ = try add(String(repeating: "abc/", count: 33) + "fichier")
        rejected { try LocalFiles.inventory(at: root) }
        print("Dossiers fictifs · \(successes) contrôles réussis")
    }
}
