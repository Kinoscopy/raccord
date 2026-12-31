import Foundation

/// Data shared with the helper. No free text is accepted for a project or a path.
struct ComparisonBrief: Codable, Equatable, Sendable {
    static let maximum = 24
    struct Clue: Codable, Equatable, Sendable {
        let same: Int
        let taken: Bool
    }
    let clues: [Clue]

    var text: String? {
        guard (2...Self.maximum).contains(clues.count),
              clues.allSatisfy({ (0...32).contains($0.same) }) else { return nil }
        var lines = [
            "Raccord · comparaison locale v2",
            "Ces fichiers ont le même nom. Tu ne connais ni leur contenu ni leur identité.",
            "Les nombres comptent les dossiers identiques à partir du dossier parent, en remontant.",
            "Ignore les pistes déjà retenues ailleurs. Un chemin similaire ne prouve rien à lui seul.",
            "Réponds en français. Donne le numéro P de la piste à vérifier en premier et ton motif en deux phrases. Si les indices manquent ou sont à égalité, réponds « indéterminé ». Ne demande aucun fichier, nom ni chemin."
        ]
        for (index, clue) in clues.enumerated() {
            let state = clue.taken ? "retenue ailleurs" : "disponible"
            lines.append("P\(index + 1) · dossiers concordants = \(clue.same) · \(state)")
        }
        return lines.joined(separator: "\n")
    }
}
