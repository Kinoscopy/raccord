import Foundation

@main
struct AdviceTests {
    static func main() {
        var passed = 0
        func check(_ ok: Bool) { precondition(ok); passed += 1 }
        let name = "Sentinelle-Couleur.wav"
        let paths = ["XL/DossierX/B/" + name, "XL/DossierY/A/" + name]
        let refs = ["/Ancien/DossierY/A/" + name, "Z:\\DossierX\\B\\" + name]
        var r = Review(rows: Matcher.rows(references: refs, inventory: paths))
        func brief(_ i: Int) -> String {
            let item = r.rows[i]
            return Advice.prepare(row: item, paths: item.ranked(), review: r) ?? ""
        }
        let text = brief(0)
        check(text.contains("P1 · dossiers concordants = 2"))
        check(text.contains("P2 · dossiers concordants = 0"))
        check(!["Dossier", name, "Ancien", "/", "\\", "wav", "XL"].contains { text.contains($0) })
        check(brief(1) == text)
        check(r.chosen.isEmpty)
        check(Advice.prepare(row: r.rows[0], paths: paths, review: r) == nil)
        check(r.choose(paths[1], for: 0))
        check(brief(1).contains("P2 · dossiers concordants = 0 · retenue ailleurs"))
        check(brief(0) == text)
        func make(_ n: Int) -> String? {
            let inventory = (0..<n).map { "D\($0)/" + name }
            let review = Review(rows: Matcher.rows(references: [name], inventory: inventory))
            return Advice.prepare(row: review.rows[0], paths: review.rows[0].ranked(), review: review)
        }
        check(make(1) == nil)
        check(make(24)?.contains("P24 ·") == true)
        check(make(25) == nil)
        print("\(passed) contrôles de la fiche IA réussis sans appel externe.")
    }
}
