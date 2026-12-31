import Foundation
import AppKit

@main
struct WorkspaceTests {
    @MainActor static func main() async throws {
        let w = Workspace()
        var checks = 0
        func check(_ ok: Bool, _ info: String) {
            guard ok else { fatalError(info) }
            checks += 1
        }
        @MainActor func waitForResult() async throws {
            for _ in 0..<1200 {
                if w.operation == nil { return }
                try await Task.sleep(nanoseconds: 10_000_000)
            }
            fatalError("Opération inachevée")
        }
        check(w.demo && w.visible.count == 8 && w.active?.id == 0, "Exemple initial")
        check(w.candidate == "Samples/Recorded/Voix 01.wav", "Première piste affichée")
        w.choose(w.candidate)
        check(w.review.chosen.count == 1, "Choix initial")
        w.filter = .check
        check(w.visible.count == 2 && w.candidate == nil && w.choices.count == 2, "Doublons")
        check(w.priority?.index == nil && w.priority?.reason == ComparisonBrief.Reason.none, "Sans indice")
        w.selected = 5
        check(w.priority?.index == 0 && w.candidate == nil && w.review.chosen[5] == nil, "Pas de sélection automatique")
        w.choose(w.choices[1])
        check(w.review.chosen[5] == "Mix/Interview 02.wav", "Une autre piste peut être retenue explicitement")
        w.filter = nil
        w.selected = 5
        w.choose(nil)
        check(w.candidate == nil && w.priority?.index == 0, "Priorité indépendante du retrait")
        w.filter = nil
        w.query = "Piano"
        check(w.visible.count == 1 && w.active?.name == "Thème piano.aif", "Filtre texte")
        w.query = "sans résultat"
        check(w.visible.isEmpty && w.candidate == nil && w.active == nil, "Vide")
        w.reset(example: false)
        check(!w.demo && w.query.isEmpty && w.visible.isEmpty && w.review.chosen.isEmpty, "Effacement")
        let fm = FileManager.default
        let box = URL(fileURLWithPath: fm.currentDirectoryPath, isDirectory: true)
            .appendingPathComponent(".build/Essai-" + UUID().uuidString, isDirectory: true)
        let root = box.appendingPathComponent("Médias", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: box) }
        let source = box.appendingPathComponent("Fiction.txt")
        let file = root.appendingPathComponent("A.wav")
        let invalid = box.appendingPathComponent("Invalide.txt")
        let original = Data("/Ancien/A.wav\n/Ancien/B.mov".utf8)
        try original.write(to: source)
        try Data().write(to: file)
        try Data().write(to: invalid)
        w.readSelection(root, folder: true)
        check(w.operation == nil && w.location.isEmpty, "Aucun inventaire avant le projet")
        w.readSelection(source, folder: false)
        try await waitForResult()
        check(w.failure == nil && w.referenceCount == 2 && w.location.isEmpty, "Lecture asynchrone")
        w.readSelection(root, folder: true)
        try await waitForResult()
        check(w.failure == nil && w.inventoryCount == 1 && w.visible.count == 2, "Inventaire asynchrone")
        check(w.candidate == "A.wav" && w.review.count(.missing) == 1, "Candidat initial du dossier")
        w.choose(w.candidate)
        w.readSelection(invalid, folder: false)
        try await waitForResult()
        check(w.failure != nil && w.review.chosen[0] == "A.wav", "Erreur non destructive")
        w.readSelection(source, folder: false)
        w.stop()
        try await Task.sleep(nanoseconds: 100_000_000)
        check(w.location == "Médias" && w.review.chosen.count == 1, "Annulation")
        w.readSelection(source, folder: false)
        try await waitForResult()
        check(w.location.isEmpty && w.review.chosen.isEmpty && w.candidate == nil, "Changement de projet")
        w.reset(example: true)
        check(w.referenceCount == 8 && w.demo && w.filter == nil, "Retour à l’exemple")
        let data = try Data(contentsOf: source)
        check(data == original, "Projet intact")
        print("\(checks) contrôles de session réussis.")
    }
}
