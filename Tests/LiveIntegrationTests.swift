import Foundation
import AppKit

/// Verifies the flow used after a panel selection, without opening a panel or Live.
@main
struct LiveIntegrationTests {
    @MainActor static func main() async throws {
        let w = Workspace()
        var count = 0
        func check(_ ok: Bool, _ why: String) {
            guard ok else { fatalError(why) }
            count += 1
        }
        @MainActor func finish() async throws {
            for _ in 0..<1200 {
                if w.operation == nil { return }
                try await Task.sleep(nanoseconds: 10_000_000)
            }
            fatalError("Opération inachevée")
        }
        let fm = FileManager.default
        let here = URL(fileURLWithPath: fm.currentDirectoryPath, isDirectory: true)
        let example = here.appendingPathComponent("Exemples/Demonstration.als")
        let folder = here.appendingPathComponent("Exemples/Medias", isDirectory: true)
        let data = try LocalFiles.readList(at: example)
        check(data.starts(with: [31, 139]), "Exemple gzip")
        let refs = try ReferenceReader.read(data: data, extension: "ALS")
        check(refs.count == 3, "Nombre de références")
        check(refs.first == "/Volumes/Ancien/Demo Project/Samples/Imported/Signal & témoin.wav", "Chemin XML fictif")
        check(w.demo && w.ableton, "Démo Live en mémoire")
        w.readSelection(example, folder: false)
        try await finish()
        check(w.ableton && !w.demo && w.project == "Demonstration.als" && w.failure == nil, "Sélection du set")
        check(w.referenceCount == 3 && w.visible.isEmpty, "Aucune recherche avant choix du dossier")
        w.readSelection(folder, folder: true)
        try await finish()
        check(w.review.rows.map(\.state) == [.unique, .check, .missing], "Trois situations du kit")
        check(w.candidate == "Samples/Imported/Signal & témoin.wav", "Chemin relatif")
        w.selected = 1
        check(w.candidate == nil && w.choices.count == 2, "Aucun homonyme présélectionné")
        w.choose("Prise B/Ambiance.wav")
        check(w.review.chosen[1] == "Prise B/Ambiance.wav", "Prise retenue")
        check(!w.review.report().contains("Ambiance") && !w.review.report().contains("/"), "Aucun nom ni chemin par défaut")
        check(w.review.report(details: true).contains("Prise B/Ambiance.wav"), "Bilan détaillé sur demande")
        w.selected = 2
        check(w.candidate == nil && w.choices.isEmpty, "Référence manquante")
        let stub = here.appendingPathComponent(".build/Erreur-\(UUID().uuidString).als")
        try data.dropLast(5).write(to: stub, options: .withoutOverwriting)
        defer { try? fm.removeItem(at: stub) }
        w.readSelection(stub, folder: false)
        try await finish()
        check(w.failure != nil && w.review.chosen[1] != nil, "Set tronqué et session préservée")
        w.reset(example: false)
        check(!w.ableton && w.location.isEmpty && w.review.rows.isEmpty, "Session effacée")
        let after = try Data(contentsOf: example)
        check(after == data, "Source inchangée")
        print("\(count) contrôles du parcours Live réussis.")
    }
}
