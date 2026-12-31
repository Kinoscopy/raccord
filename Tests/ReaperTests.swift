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
        print("\(count) contrôles REAPER réussis • 3 références du kit • 4 cas de priorité et recalcul après retrait")
    }
}
