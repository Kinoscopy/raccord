import Foundation

/// Essai autonome du lecteur Raccord. Aucun lancement de REAPER, moteur IA
/// ou sélecteur. Les WAV du kit sont uniquement inventoriés.
@main
struct ReaperTests {
    static func main() throws {
        var count = 0
        func check(_ ok: Bool, _ why: String) {
            guard ok else { fatalError(why) }
            count += 1
        }
        let args = CommandLine.arguments
        guard (1...3).contains(args.count) else {
            fatalError("Arguments attendus • fichier RPP et dossier Medias facultatif")
        }
        let file = URL(fileURLWithPath: args.count > 1 ? args[1] : "Exemples/Demo-REAPER.rpp").absoluteURL.standardizedFileURL
        let folder = URL(fileURLWithPath: args.count == 3 ? args[2] : "Exemples/Medias",
                         isDirectory: true).absoluteURL.standardizedFileURL
        let data = try LocalFiles.readList(at: file)
        let refs = try ReferenceReader.read(data: data, extension: file.pathExtension)
        let files = try LocalFiles.inventory(at: folder)
        let kit = Review(rows: Matcher.rows(references: refs, inventory: files))
        check(refs.count == 3 && files.count == 3, "Nombre de références et de fichiers du kit")
        check(kit.rows.map(\.state) == [.unique, .check, .missing], "Trois situations du kit")
        check(kit.rows[0].candidates == ["Samples/Imported/Signal & témoin.wav"], "Nom accentué")
        check(kit.rows[2].name == "Voix absente.wav", "Référence sans correspondance")
        let info = Advice.rankedComparison(row: kit.rows[1], review: kit)
        check(info.paths == ["Prise A/Ambiance.wav", "Prise B/Ambiance.wav"], "Ordre des homonymes")
        check(info.brief?.result?.index == 0 && kit.chosen.isEmpty, "Priorité sans sélection")
        let after = try LocalFiles.readList(at: file)
        check(after == data, "Source RPP intacte")

        // Les quatre situations du lecteur JavaScript, avec un doublon imbriqué,
        // un enregistrement hors SOURCE et une source réseau à écarter.
        let project = #"""
        <REAPER_PROJECT 0.1 "7.0/win64" 1700000000
          <TRACK
            FILE "extra.wav"
            <ITEM
              <SOURCE WAVE
                FILE "D:\Film\Prises\Voix\Été 01.wav" 1
              >
            >
            <ITEM
              <SOURCE SECTION
                <SOURCE WAVE
                  FILE "D:\Film\Prises\Voix\Été 01.wav" 1
                >
              >
            >
            <ITEM
              <SOURCE WAVE
                FILE "../Prises/Voix/Été 01.wav"
              >
            >
          >
          <TRACK
            <ITEM
              <SOURCE WAVE
                FILE 'Médias/Ambiances/Rue calme.wav'
              >
            >
            <ITEM
              <SOURCE WAVE
                FILE "Son/Pluie.wav"
              >
            >
            <ITEM
              <SOURCE WAVE
                FILE "//nas/ref.wav"
              >
            >
          >
        >
        """#
        let text = "\u{FEFF}" + project.replacingOccurrences(of: "\n", with: "\r\n")
        let parsed = try ReferenceReader.read(data: Data(text.utf8), extension: "RPP")
        check(parsed == [#"D:\Film\Prises\Voix\Été 01.wav"#, "../Prises/Voix/Été 01.wav",
                         "Médias/Ambiances/Rue calme.wav", "Son/Pluie.wav"], "Lecture, dédoublonnage et exclusions")
        let inventory = ["A/Prises/Voix/Été 01.wav", "B/Voix/Été 01.wav", "C/Été 01.wav",
                         "A/Ambiances/Rue calme.wav", "B/Ambiances/Rue calme.wav", "A/Pluie.wav", "B/Pluie.wav"]
        var review = Review(rows: Matcher.rows(references: parsed, inventory: inventory))
        func verify(_ row: Int, _ values: [Int], _ index: Int?, _ reason: ComparisonBrief.Reason) {
            let item = Advice.rankedComparison(row: review.rows[row], review: review)
            guard let brief = item.brief, let result = brief.result, let message = brief.text else {
                fatalError("Comparaison manquante")
            }
            check(brief.clues == values.map { ComparisonBrief.Clue(same: abs($0), taken: $0 < 0) },
                  "Indices et réservations")
            check(result.reason == reason && result.index == index, "Priorité calculée")
            check(!["Voix", "Été", "Ambiances", "Pluie", ".wav", "/", "\\"].contains { message.contains($0) }
                  && message.rangeOfCharacter(from: .decimalDigits) == nil, "Constat sans nom, chemin ni numéro")
        }
        verify(0, [2, 1, 0], 0, .priority)
        check(review.chosen.isEmpty, "Aucune réservation automatique")
        check(review.choose(inventory[0], for: 0), "Choix explicite")
        verify(1, [-2, 1, 0], 1, .priority)
        check(!review.choose(inventory[0], for: 1), "Double attribution interdite")
        verify(2, [1, 1], nil, .tie)
        verify(3, [0, 0], nil, .none)
        check(review.chosen == [0: inventory[0]], "L’explication ne modifie aucun choix")
        check(review.choose(nil, for: 0), "Retrait du choix")
        verify(1, [2, 1, 0], 0, .priority)
        check(review.chosen.isEmpty, "Retour à l’état initial")

        let demo = try ReferenceReader.reaperDemo()
        let disk = try ReferenceReader.readProject(data: data, extension: "RpP")
        check(demo.paths == refs && demo.files.sorted() == files.sorted(), "Parité de l’exemple intégré et du kit")
        check(demo.usage == disk.usage && disk.usage.count == 3, "Même contexte de pistes en mémoire et sur disque")
        check(disk.usage[refs[1]] == "Piste 2 · Ambiance · 1 utilisation", "Contexte de la prise à comparer")
        let backup = try ReferenceReader.readProject(data: Data(text.utf8), extension: "RpP-BaK")
        check(backup.paths == parsed && backup.usage.count == parsed.count, "Sauvegarde avec BOM et CRLF")
        check(backup.usage[parsed[0]] == "Piste 1 · 2 utilisations", "Source imbriquée et première piste sans nom")

        func source(_ path: String) -> String {
            "<SOURCE WAVE\nFILE \"\(path)\"\n>"
        }
        func item(_ path: String) -> String {
            "<ITEM\n\(source(path))\n>"
        }
        let root = #"<REAPER_PROJECT 0.1 "7.0/win64" 1700000000"#
        let mixed = """
        \(root)
          <NOTES
            \(source("Projet.wav"))
          >
          <TRACK
            NAME "Vide"
          >
          <TRACK
            NAME "Prise témoin"
            <FXCHAIN
              \(source("Effet.wav"))
            >
            <ITEM
              <NOTES
                \(source("Annotation.wav"))
              >
              \(source("Son.wav"))
            >
            \(item("son.wav"))
          >
          <TRACK
          >
          <TRACK
            NAME "Autre"
            \(item("Son.wav"))
            \(item("\\\\serveur\\partage\\son.wav"))
            \(item("file://serveur/dossier/son.wav"))
            \(item("https://example.invalid/son.wav"))
          >
          <TRACK
            NAME "Voix\u{0007}test"
            \(item("Voix.wav"))
          >
        >
        """
        let usage = try ReferenceReader.readProject(data: Data(mixed.utf8), extension: "rpp")
        check(usage.paths == ["Son.wav", "son.wav", "Voix.wav"], "Casse préservée, effets, notes et réseau exclus")
        check(usage.usage.count == 3, "Aucun contexte pour les références exclues")
        check(usage.usage["Son.wav"] == "Piste 2 · Prise témoin · 2 utilisations", "Première piste conservée malgré les pistes vides")
        check(usage.usage["son.wav"] == "Piste 2 · Prise témoin · 1 utilisation", "Comptage sensible à la casse")
        let cleanName = usage.usage["Voix.wav"] ?? ""
        check(cleanName.hasPrefix("Piste 5 · ") && cleanName.hasSuffix("1 utilisation") &&
              cleanName.rangeOfCharacter(from: .controlCharacters) == nil, "Aucun caractère de contrôle dans le contexte")

        func rejected(_ input: String, _ why: String) {
            do {
                _ = try ReferenceReader.readProject(data: Data(input.utf8), extension: "rpp")
                fatalError(why)
            } catch {
                count += 1
            }
        }
        rejected(project + "\n" + project, "Deux projets juxtaposés")
        rejected(project.replacingOccurrences(of: "extra.wav", with: "extra\0.wav"), "Octet nul hors d’un média")
        rejected(String(project.dropLast()), "Racine non refermée")
        rejected("HORS_PROJET\n" + project, "Texte avant la racine")
        rejected(project + "\n" + source("Intrus.wav"), "Source après la racine")
        let nested = String(repeating: "<SOURCE SECTION\n", count: 130) + source("Fond.wav") +
                     String(repeating: "\n>", count: 130)
        rejected("\(root)\n<TRACK\n<ITEM\n\(nested)\n>\n>\n>", "Imbrication excessive")
        print("\(count) contrôles REAPER réussis • 3 références du kit • 4 cas de priorité et recalcul après retrait")
    }
}
