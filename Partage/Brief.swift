import Foundation

/// Calcul local, commun à l'interface et au service XPC. L'indice est celui de
/// la liste complète (base zéro), jamais de la liste filtrée à l'écran.
struct ComparisonBrief: Codable, Equatable, Sendable {
    static let maximum = 24   // Limite de l'explication facultative uniquement.
    struct Clue: Codable, Equatable, Sendable {
        let same: Int
        let taken: Bool
    }
    let clues: [Clue]

    enum Reason: String, Sendable { case priority, tie, none, unavailable }
    struct Result: Equatable, Sendable {
        let reason: Reason
        let index: Int?
        let same: Int
        let tied: Int
        let excluded: Int

        var title: String {
            if let index { return "P\(index + 1) à vérifier en premier" }
            return "Indéterminé"
        }
        // Avis purement local. Il reste disponible sans modèle, indépendamment de la réponse.
        var warning: String {
            switch reason {
            case .priority: return "Les dossiers concordent, mais le contenu du média reste à vérifier."
            case .tie: return "Les dossiers ne permettent pas de départager ces médias."
            case .none: return "Le nom du fichier seul ne permet pas de reconnaître le média."
            case .unavailable: return "Aucun fichier n’est disponible. Vérifie les associations déjà retenues."
            }
        }

        var detail: String {
            let folders = same == 1 ? "un dossier commun" : "\(same) dossiers communs"
            let detail: String
            switch reason {
            case .priority:
                detail = same == 1
                    ? "Seul ce fichier disponible se trouve dans un dossier du même nom que celui de la référence."
                    : "Ce fichier a le plus de dossiers communs avec la référence (\(same) de suite depuis le dossier parent)."
            case .tie:
                detail = "\(tied) fichiers à égalité avec \(folders)."
            case .none:
                detail = "Aucun dossier parent commun parmi les fichiers disponibles."
            case .unavailable:
                return "Tous les fichiers sont déjà retenus pour d’autres médias."
            }
            if excluded == 0 { return detail }
            return detail + (excluded == 1 ? " Un fichier déjà retenu a été écarté." :
                              " \(excluded) fichiers déjà retenus ont été écartés.")
        }
        // Seulement des phrases prédéfinies. Même la position et le score
        // de la meilleure piste restent inconnus du modèle.
        var context: String {
            let fact: String
            switch reason {
            case .priority: fact = "Un seul emplacement disponible partage le plus de dossiers consécutifs avec la référence, à partir du dossier parent. Il existe au moins un dossier commun."
            case .tie: fact = "Plusieurs emplacements disponibles partagent autant de dossiers consécutifs à partir du dossier parent. La priorité est indéterminée."
            case .none: fact = "Aucun emplacement disponible ne partage le dossier parent de la référence. La priorité est indéterminée."
            case .unavailable: fact = "Tous les emplacements ont déjà été retenus ailleurs. Aucune piste n’est disponible. La priorité est indéterminée."
            }
            return excluded > 0 && reason != .unavailable
                ? fact + "\nLes emplacements déjà retenus ailleurs sont exclus du calcul." : fact
        }
    }

    var result: Result? {
        guard clues.count >= 2 else { return nil }
        var highest = -1, tied = 0, excluded = 0
        var position: Int?
        for (i, clue) in clues.enumerated() {
            guard (0...32).contains(clue.same) else { return nil }
            if clue.taken { excluded += 1; continue }
            if clue.same > highest {
                highest = clue.same
                position = i
                tied = 1
            } else if clue.same == highest {
                tied += 1
            }
        }
        let reason: Reason
        if highest < 0 { reason = .unavailable }
        else if highest == 0 { reason = .none }
        else if tied > 1 { reason = .tie }
        else { reason = .priority }
        return Result(reason: reason, index: reason == .priority ? position : nil,
                      same: max(0, highest), tied: tied, excluded: excluded)
    }

    var text: String? {
        guard clues.count <= Self.maximum, let result else { return nil }
        return result.context + "\nÉcris une seule phrase en français, sans titre ni guillemets, en vingt mots maximum. Commence exactement par Comparer ou Écouter. Décris un geste suivi de « pour repérer » et d’un seul défaut observable par ce geste. Associe les durées à une coupure, les formes d’onde à un décalage ou l’écoute à un bruit. Ne nomme aucun fichier. Arrête la phrase au défaut. Évite toute décision, tout classement, toute action sur les fichiers et tout rappel du constat ou de l’avertissement."
    }
}
