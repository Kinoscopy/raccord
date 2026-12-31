import Foundation
import AppKit

/// Parcours de la fenêtre sur le kit fictif et une sauvegarde synthétique.
@main
struct ReaperWorkspaceTests {
    @MainActor static func main() async throws {
        var count = 0
        func check(_ ok: Bool, _ why: String) {
            guard ok else { fatalError(why) }
            count += 1
        }
        let w = Workspace()
        @MainActor func load(_ file: URL, folder: Bool = false) async throws {
            w.readSelection(file, folder: folder)
            for _ in 0..<1200 {
                if w.operation == nil { return }
                try await Task.sleep(nanoseconds: 10_000_000)
            }
            fatalError("Opération inachevée")
        }

        let fm = FileManager.default
        let here = URL(fileURLWithPath: fm.currentDirectoryPath, isDirectory: true)
        let example = here.appendingPathComponent("Exemples/Demo-REAPER.rpp")
        let folder = here.appendingPathComponent("Exemples/Medias", isDirectory: true)
        let session = w.sessionID
        check(w.demo && w.ableton && w.activeUsage == nil, "Accueil Ableton")
        w.query = "Piano"
        w.filter = .unique
        w.showReaperDemo()
        check(w.demo && w.reaper && !w.ableton && w.sessionID != session, "Bascule vers REAPER")
        check(w.query.isEmpty && w.filter == nil && w.referenceCount == 3 && w.inventoryCount == 3, "Kit en mémoire")
        check(w.visible.map(\.state) == [.unique, .check, .missing], "Trois situations du kit")
        check(w.active?.name == "Ambiance.wav" && w.activeUsage?.contains("Ambiance") == true, "Homonyme actif")
        check(w.priority?.index == 0 && w.candidate == nil && w.review.chosen.isEmpty, "Aucune prise imposée")
        check(w.choices == ["Prise A/Ambiance.wav", "Prise B/Ambiance.wav"], "Comparaison disponible")
        w.query = "piste 2"
        check(w.visible.count == 1 && w.active?.name == "Ambiance.wav", "Recherche par numéro de piste")
        w.query = "Piste 20"
        check(w.visible.isEmpty && w.activeUsage == nil, "Numéro de piste exact")
        w.query = ""
        w.query = "Piste 2"
        w.query = ""
        let demoUsage = w.activeUsage
        let brief = w.comparison
        check(brief?.text != nil, "Contexte des contrôles")
        w.readSelection(folder, folder: true)
        check(w.operation == nil, "Aucun inventaire en démonstration")
        w.choose(w.choices[1])
        w.query = "absente"
        check(w.active?.state == .missing && w.activeUsage?.contains("Voix") == true, "Piste du média absent")
        w.query = "aucun-résultat"
        check(w.activeUsage == nil && w.comparison == nil, "Contexte masqué sans sélection")
        try await load(example)
        check(w.failure == nil && !w.demo && w.reaper && w.referenceCount == 3, "Import du kit sur disque")
        check(w.review.chosen.isEmpty && w.activeUsage == nil && w.location.isEmpty, "Attente du dossier")
        try await load(folder, folder: true)
        w.selected = 1
        check(w.activeUsage == demoUsage && w.comparison == brief, "Même contexte dans le kit et la démo")

        let box = here.appendingPathComponent(".build/Reaper-" + UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: box, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: box) }
        let backup = box.appendingPathComponent("Copie.RPP-BAK")
        let invalid = box.appendingPathComponent("Incomplet.rpp")
        let list = box.appendingPathComponent("Liste.txt")
        let reference = #"D:\Film\Prise A\Ambiance.wav"#
        let uniqueName = "StudioTestConfidentiel"
        let item = """
          <ITEM
            <SOURCE WAVE
              FILE "\(reference)"
            >
          >
        """
        let data = Data("""
        <REAPER_PROJECT 0.1 "7.0/win64" 1700000000
          <TRACK
            NAME "\(uniqueName)"
          \(item)
          \(item)
          >
        >
        """.utf8)
        try data.write(to: backup)
        try Data("<REAPER_PROJECT\n<TRACK".utf8).write(to: invalid)
        try Data(reference.utf8).write(to: list)
        try await load(backup)
        check(w.failure == nil && w.reaper && w.referenceCount == 1, "Sauvegarde avec référence répétée")
        try await load(folder, folder: true)
        check(w.activeUsage?.contains(uniqueName) == true && w.activeUsage?.contains("2") == true, "Nom et occurrences")
        w.query = uniqueName.lowercased()
        check(w.visible.count == 1 && w.activeUsage?.contains(uniqueName) == true, "Recherche par nom de piste")
        w.query = ""
        check(w.comparison == brief && w.comparison?.text?.contains(uniqueName) == false, "Piste hors des demandes au modèle")
        check(!w.review.report().contains(uniqueName) && !w.review.report(details: true).contains(uniqueName), "Piste hors des deux bilans")
        w.choose("Prise B/Ambiance.wav")
        try await load(invalid)
        check(w.failure != nil && w.review.chosen.count == 1 && w.activeUsage?.contains(uniqueName) == true, "Erreur non destructive")
        try await load(list)
        try await load(folder, folder: true)
        check(!w.reaper && w.active?.original == reference && w.activeUsage == nil, "Même chemin sans contexte résiduel")
        w.readSelection(backup, folder: false)
        w.showReaperDemo()
        try await Task.sleep(nanoseconds: 100_000_000)
        check(w.demo && w.operation == nil && w.activeUsage == demoUsage, "Chargement annulé au retour en démo")
        w.reset(example: true)
        check(w.ableton && w.demo && w.activeUsage == nil && w.review.chosen.isEmpty, "Retour à Live")
        w.showReaperDemo()
        w.reset(example: false)
        check(w.activeUsage == nil && !w.demo && w.project.isEmpty && w.choices.isEmpty, "Effacement")
        let after = try Data(contentsOf: backup)
        check(after == data, "Sauvegarde intacte")
        print("\(count) contrôles du parcours REAPER réussis.")
    }
}
