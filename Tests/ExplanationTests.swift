import Foundation

@main
struct ExplanationTests {
    static func main() throws {
        let data = try Data(contentsOf: URL(fileURLWithPath: "PC/explications.json"))
        let cases = try JSONDecoder().decode([String:[String]].self, from: data)
        var count = 0
        for group in ["valid", "invalid"] {
            guard let samples = cases[group], !samples.isEmpty else { fatalError("Cas de test absents") }
            for (index, sample) in samples.enumerated() {
                precondition(Explanation.allowed(sample) == (group == "valid"), "Cas \(group) \(index + 1)")
                count += 1
            }
        }
        print("\(count) contrôles du filtre 1.3.2 réussis sur les cas communs Mac et Windows.")
    }
}
