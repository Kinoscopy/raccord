import Foundation

@main
struct AdviceTests {
    static func main() {
        var passed = 0
        func check(_ ok: Bool) { precondition(ok, "Test \(passed + 1)"); passed += 1 }
        typealias Brief = ComparisonBrief
        func make(_ values: [Int]) -> Brief {
            Brief(clues: values.map { .init(same: abs($0), taken: $0 < 0) })
        }

        func expectedWarning(for reason: Brief.Reason) -> String {
            switch reason {
            case .priority: return "Les dossiers concordent, mais le contenu du média reste à vérifier."
            case .tie: return "Les dossiers ne permettent pas de départager ces médias."
            case .none: return "Le nom du fichier seul ne permet pas de reconnaître le média."
            case .unavailable: return "Aucun fichier n’est disponible. Vérifie les associations déjà retenues."
            }
        }
        let warnings = [Brief.Reason.priority, .tie, .none, .unavailable].map { expectedWarning(for: $0) }
        check(Set(warnings).count == 4)

        // Les dix cas publiés pour la 1.2, puis des cas limites.
        let cases: [([Int], Int?, Brief.Reason)] = [
            ([3,0],0,.priority), ([0,3],1,.priority), ([2,1],0,.priority), ([1,2],1,.priority),
            ([-3,2,1],1,.priority), ([-3,1,2],2,.priority), ([2,2],nil,.tie),
            ([0,0],nil,.none), ([-3,1,1],nil,.tie), ([-2,0],nil,.none),
            ([-3,-2],nil,.unavailable), ([1,1,2],2,.priority), ([32,32,1],nil,.tie)
        ]
        for (values, index, reason) in cases {
            let item = make(values)
            check(item.result?.reason == reason && item.result?.index == index)
            check(item.text != nil && item.text!.rangeOfCharacter(from: .decimalDigits) == nil)
            check(item.result?.warning == expectedWarning(for: reason))
            check(!warnings.contains { item.text!.contains($0) })
        }
        check(make([3,0]).text == make([0,24]).text)
        check(make([3,0]).text != make([2,2]).text)
        check(make([-1,2]).text!.contains("exclus du calcul"))
        check(make([1]).result == nil && make([]).text == nil && make([33,1]).result == nil)
        check(Brief(clues:[.init(same:-1,taken:true),.init(same:0,taken:false)]).result == nil)
        check(make(Array(repeating:1,count:24)).text != nil)
        let many = make(Array(repeating:0,count:49999)+[1])
        check(many.result?.index == 49999 && many.text == nil)
        // Les mêmes avertissements restent accessibles au-delà des 24 pistes de l’IA.
        for (values, _, reason) in cases {
            let localOnly = make(values + Array(repeating: -1, count: 25))
            check(localOnly.text == nil && localOnly.result?.warning == expectedWarning(for: reason))
        }
        let name = "Sentinelle-Couleur.wav"
        let paths = ["XL/DossierX/B/" + name, "XL/DossierY/A/" + name]
        let refs = ["/Ancien/DossierY/A/" + name, "Z:\\DossierX\\B\\" + name]
        var r = Review(rows: Matcher.rows(references: refs, inventory: paths))
        func brief(_ i: Int) -> Brief {
            let row = r.rows[i]
            return Advice.brief(row: row, paths: row.ranked(), review: r)!
        }
        let text = brief(0).text!
        check(brief(0).clues.map(\.same) == [2,0])
        check(!["Dossier", name, "Ancien", "/", "\\", "wav", "XL", "P1", "P2"].contains { text.contains($0) })
        check(brief(1).text == text && r.chosen.isEmpty)
        check(Advice.brief(row: r.rows[0], paths: paths, review: r) == nil)
        check(r.choose(paths[1], for: 0))
        check(brief(1).clues.map(\.taken) == [false,true] && brief(0).text == text)
        check(r.choose(paths[0], for: 0))
        check(brief(1).result?.index == nil && brief(1).result?.reason == Brief.Reason.none)
        check(r.choose(nil, for: 0) && brief(1).result?.index == 0)
        check(LinkRow.sharedParents(["Été"], with:"Mix/E\u{301}té/f.wav") == 1)
        check(LinkRow.sharedParents(["été"], with:"Mix/Été/f.wav") == 0)
        check(LinkRow.sharedParents([".","B"], with:"B/./f.wav") == 0)

        check(LinkRow.sharedParents(["Voix"], with: "Mix\\Voix/f.wav") == 0)
        check(LinkRow.sharedParents(["Mix\\Voix"], with: "Mix\\Voix/f.wav") == 1)

        // Vérification indépendante par tri de toutes les listes de 2 à 5 pistes
        // pour quatre scores et les deux états de réservation.
        var count = 0
        for size in 2...5 {
            for code in 0..<(1 << (size*3)) {
                let items: [Brief.Clue] = (0..<size).map { i in
                    let v = (code >> (3*i)) & 7
                    return Brief.Clue(same: v & 3, taken: v >= 4)
                }
                let ranked = items.indices.filter { !items[$0].taken }.sorted { items[$0].same > items[$1].same }
                let expected: Brief.Reason
                if ranked.isEmpty { expected = .unavailable }
                else if items[ranked[0]].same == 0 { expected = .none }
                else if ranked.count > 1 && items[ranked[0]].same == items[ranked[1]].same { expected = .tie }
                else { expected = .priority }
                let value = Brief(clues:items).result!
                precondition(value.reason == expected && value.index == (expected == .priority ? ranked.first : nil))
                precondition(value.warning == expectedWarning(for: expected))
                count += 1
            }
        }
        print("\(passed) contrôles de priorité et de confidentialité réussis. \(count) combinaisons conformes.")
    }
}
