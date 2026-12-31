import Foundation

/// Tests du parcours complet. Toutes les données sont créées dans un dossier unique
/// sous .build. Aucun chemin contenu dans un projet n'est ouvert par les tests.
@main
struct MatchingTests {
    private struct Failure: LocalizedError {
        let name: String
        var errorDescription: String? { "Contrôle non validé : \(name)" }
    }

    static func main() throws {
        var count = 0
        func verify(_ condition: Bool, _ label: String) throws {
            if !condition { throw Failure(name: label) }
            count += 1
        }
        let fm = FileManager.default
        let build = URL(fileURLWithPath: fm.currentDirectoryPath, isDirectory: true)
            .appendingPathComponent(".build", isDirectory: true)
        let root = build.appendingPathComponent("Reprise-test-" + UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: root) }
        let folder = root.appendingPathComponent("Inventaire", isDirectory: true)
        let tracks = [
            "AAA_SENTINEL/Plateau.wav", "Son/Jour-1/Plateau.wav", "Video/Plan 01.mov",
            "Direct/Unique.wav", "Prises/CAMÉRA.wav", "Autre/Case.wav", "Vignette.PNG"
        ]
        for relative in tracks + [".Dossier/Masque.wav", "Direct/.Fichier.wav"] {
            let item = folder.appendingPathComponent(relative)
            try fm.createDirectory(at: item.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data("Fictif".utf8).write(to: item, options: .withoutOverwriting)
        }
        let alias = folder.appendingPathComponent("Inconnu.wav")
        try fm.createSymbolicLink(at: alias, withDestinationURL: folder.appendingPathComponent(tracks[0]))
        let available = try LocalFiles.inventory(at: folder)
        try verify(available == tracks.sorted(), "inventaire déterministe, liens et éléments masqués exclus")
        try verify(available.allSatisfy { !$0.hasPrefix("/") }, "chemins relatifs uniquement")

        func inspect(_ original: String, _ ext: String) throws -> Review {
            let file = root.appendingPathComponent("Projet." + ext)
            let data = Data(original.utf8)
            try data.write(to: file, options: .withoutOverwriting)
            let input = try LocalFiles.readList(at: file)
            try verify(input == data, "lecture intacte " + ext)
            let paths = try ReferenceReader.read(data: input, extension: file.pathExtension)
            let rows = Matcher.rows(references: paths, inventory: available)
            try verify(rows.map(\.original) == paths, "ordre des références " + ext)
            try verify(rows.map(\.id) == Array(paths.indices), "identifiants " + ext)
            return Review(rows: rows)
        }

        let txt = """
        C:\\ANCIEN_SENTINEL\\Son\\Jour-1\\Plateau.wav
        ../Plan 01.mov
        /Prise A/Unique.wav
        /Prise B/Unique.wav
        /Absent/Inconnu.wav
        /Pendant/CAMÉRA.wav
        /Sensibilité/case.wav
        /Prise A/Unique.wav
        /Masque.wav
        """
        var review = try inspect(txt, "txt")
        let rows = review.rows
        try verify(rows.count == 8 && review.chosen.isEmpty, "pas de doublon ou de sélection implicite")
        try verify(rows.map(\.state) == [.check, .unique, .check, .check, .missing, .unique, .missing, .missing],
                   "classement, casse, accents Unicode et noms répétés")
        try verify(review.count(.picked) == 0 && review.count(.unique) == 2 &&
                   review.count(.check) == 3 && review.count(.missing) == 3, "décompte initial")
        try verify(rows[0].name == "Plateau.wav", "séparateurs Windows")
        try verify(rows[0].ranked() == [tracks[1], tracks[0]], "suffixe prioritaire sans écarter un homonyme")
        try verify(rows[2].repeatedReference && rows[2].candidates == [tracks[3]],
                   "deux références convergentes nécessitent une décision")
        try verify(rows[4].ranked().isEmpty && rows[1].ranked() == [tracks[2]], "zéro ou une piste")
        try verify(review.matching(nil, "  pRiSe \n").map(\.id) == [2,3], "recherche sans casse")
        try verify(review.matching(.missing, "  ").map(\.id) == [4,6,7], "filtre seul")
        try verify(review.matching(.check, "prise B").map(\.id) == [3], "filtre et recherche")
        try verify(review.matching(.unique, "plateau").isEmpty, "filtre sans résultat")
        try verify(review.matching(nil, "").count == rows.count, "liste complète")
        let initialSummary = review.report()
        try verify(!initialSummary.contains("SENTINEL") && !initialSummary.contains(".wav") &&
                   !initialSummary.contains(".mov") && !initialSummary.contains("/"), "discrétion du bilan")
        try verify(review.report(details: true).contains("ANCIEN_SENTINEL") &&
                   review.report(details: true).contains(tracks[2]), "les détails sont explicites")

        try verify(!review.choose(tracks[3], for: -1) && !review.choose(nil, for: rows.count),
                   "indices étrangers refusés")
        try verify(!review.choose(tracks[0], for: 4) && !review.choose("../inconnu", for: 0),
                   "seuls les candidats du média sont admis")
        try verify(review.choose(tracks[0], for: 0) && review.status(rows[0]) == .picked, "choix d’un homonyme")
        try verify(review.inUse(tracks[0], except: 1) && !review.inUse(tracks[0], except: 0),
                   "réservation de la destination")
        try verify(!review.choose(tracks[2], for: 0) && review.chosen[0] == tracks[0],
                   "un choix refusé préserve le précédent")
        try verify(!review.report().contains("SENTINEL") &&
                   review.report(details: true).contains("AAA_SENTINEL"), "bilan discret après sélection")
        try verify(review.choose(tracks[1], for: 0) && !review.inUse(tracks[0], except: 1),
                   "changement de choix et libération de l’ancien")
        try verify(review.choose(tracks[3], for: 2), "premier usage d’une piste commune")
        try verify(!review.choose(tracks[3], for: 3) && review.status(rows[3]) == .check,
                   "collision sur une destination")
        try verify(review.matching(.picked, "unique").map(\.id) == [2] &&
                   review.count(.picked) == 2 && review.count(.check) == 1, "décompte et filtre dynamiques")
        try verify(review.choose(nil, for: 2) && review.choose(tracks[3], for: 3),
                   "réattribution après annulation")
        try verify(review.choose(nil, for: 3) && review.choose(nil, for: 0) &&
                   review.chosen.isEmpty && review.report() == initialSummary, "réversibilité totale")

        let rpp = try inspect("""
            <REAPER_PROJECT 0.1
              <TRACK
                <ITEM
                  <SOURCE WAVE
                    FILE "Mix/Plateau.wav" 1
                  >
                >
              >
            >
            """, "rpp")
        try verify(rpp.count(.check) == 1 && rpp.rows[0].ranked() == [tracks[0], tracks[1]],
                   "égalité des suffixes, ordre stable")
        let xml = try inspect("""
            <!DOCTYPE fcpxml>
            <fcpxml><resources><asset id="r1">
              <media-rep kind="original-media" src="file:///Montage/Plan%2001.mov"/>
              <media-rep kind="proxy-media" src="file:///Montage/Proxy.mov"/>
            </asset></resources></fcpxml>
            """, "fcpxml")
        try verify(xml.rows.count == 1 && xml.rows[0].candidates == [tracks[2]],
                   "média original décodé sans proxy")
        let located = try LocalFiles.checkedFile(xml.rows[0].candidates[0], under: folder)
        try verify(located.path == folder.appendingPathComponent(tracks[2]).path,
                   "nouvelle vérification avant localisation")
        try verify((try LocalFiles.inventory(at: folder)) == available, "inventaire inchangé")
        try verify((try LocalFiles.readList(at: root.appendingPathComponent("Projet.txt"))) == Data(txt.utf8),
                   "liste source intacte")
        try verify(Review().matching(nil, "").isEmpty && Review().count(.picked) == 0, "état initial")
        let demo = Example.review()
        try verify(demo.rows.count == 8 && demo.count(.unique) == 5 && demo.count(.check) == 2 &&
                   demo.count(.missing) == 1 && demo.chosen.isEmpty, "démonstration intégrée")
        print("\(count) contrôles de rapprochement et de parcours réussis.")
    }
}
