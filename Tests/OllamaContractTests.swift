import Foundation

/// Contrat JSON d’Ollama. Aucun transport n’est lié à ce programme.
/// Les données fictives servent à distinguer ce qui est reçu de ce qui est transmis.
@main
struct OllamaContractTests {
    private static let question = "Bilan fictif : 3 références, 1 retrouvée, 1 ambiguë, 1 absente."
    private static let conseil = "La durée peut aider à distinguer les prises."
    private static let qwen = "qwen3:8b"
    private static let mistral = "mistral:7b"
    private static let alias = "atelier:latest"
    private static let marqueur = "NE_PAS_REPRENDRE"
    private typealias JSON = [String: Any]

    private enum Cas: CaseIterable {
        case qwenLocal, mistralLocal, tagCloud, plusCharge, aliasCloud, hoteDistant
        case capacitesAbsentes, projection, reponseCloud, modeleSubstitue, fluxInacheve, sansTexte

        var modele: String {
            switch self {
            case .mistralLocal: return mistral
            case .tagCloud: return "qwen3-coder:480b-cloud"
            case .plusCharge: return "mistral:latest"
            case .aliasCloud, .hoteDistant: return alias
            default: return qwen
            }
        }

        // La profondeur atteinte compte autant que le résultat. Un refus lors
        // de /api/show ne doit jamais provoquer de requête de génération.
        var attendu: (BridgeFailure?, Int) {
            switch self {
            case .qwenLocal, .mistralLocal: return (nil, 3)
            case .tagCloud: return (.invalid, 0)
            case .plusCharge: return (.changed, 1)
            case .aliasCloud, .hoteDistant: return (.rejected, 2)
            case .capacitesAbsentes, .projection: return (.incompatible, 2)
            case .reponseCloud: return (.rejected, 3)
            case .modeleSubstitue: return (.changed, 3)
            case .fluxInacheve: return (.incompatible, 3)
            case .sansTexte: return (.emptyReply, 3)
            }
        }
    }

    private static func details(_ id: String) -> JSON {
        let famille = id == mistral ? "llama" : "qwen3"
        return ["parent_model": "", "format": "gguf", "family": famille, "families": [famille],
                "parameter_size": id == mistral ? "7.2B" : "8.2B", "quantization_level": "Q4_K_M"]
    }

    /// Forme de ProcessModelResponse. Pas de champ capabilities requis sur /api/ps.
    private static func charge(_ id: String, _ index: Int) -> JSON {
        ["name": id, "model": id, "digest": String(repeating: String(index), count: 64),
         "size": 4_510_000_000 + index, "details": details(id), "context_length": 8192,
         "size_vram": id == mistral ? 0 : 4_500_000_000,
         "expires_at": "2099-01-01T10:00:00Z"]
    }

    private static func inventaire() -> JSON {
        ["models": [charge(qwen, 1), charge(mistral, 2), charge(alias, 3),
                    charge("qwen3-coder:480b-cloud", 4), charge("mistral:cloud", 5)]]
    }

    private static func fiche(_ cas: Cas) -> JSON {
        let famille = cas.modele == mistral ? "llama" : "qwen3"
        var fiche: JSON = [
            "details": details(cas.modele), "capabilities": ["completion", "tools"],
            "template": marqueur, "system": marqueur, "parameters": "temperature 0.9\nnum_ctx 8192",
            "model_info": ["general.architecture": famille, "\(famille).context_length": 32768] as JSON
        ]
        if cas.modele == qwen {
            fiche["capabilities"] = ["completion", "tools", "thinking"]
            fiche["thinking"] = ["values": [false, true], "default": true] as JSON
        }
        switch cas {
        case .aliasCloud: fiche["remote_model"] = "modele-distant"
        case .hoteDistant: fiche["remote_host"] = "https://simulation.invalid"
        case .capacitesAbsentes: fiche.removeValue(forKey: "capabilities")
        case .projection: fiche["capabilities"] = ["embedding"]
        default: break
        }
        return fiche
    }

    private static func reponse(_ cas: Cas) -> JSON {
        var message = ["role": "assistant", "content": cas == .sansTexte ? "" : conseil]
        if cas.modele == qwen { message["thinking"] = marqueur }
        var objet: JSON = ["model": cas == .modeleSubstitue ? mistral : cas.modele,
                           "created_at": "2026-01-01T12:00:00Z", "message": message,
                           "done": cas != .fluxInacheve, "eval_count": 8, "total_duration": 91000000]
        if cas != .fluxInacheve { objet["done_reason"] = "stop" }
        if cas == .reponseCloud { objet["remote_host"] = "https://simulation.invalid" }
        return objet
    }

    private static func verifierCorps(_ data: Data, modele: String) throws {
        let objet = try JSONSerialization.jsonObject(with: data) as! JSON
        precondition(Set(objet.keys) == ["model", "stream", "think", "options", "messages"])
        precondition(objet["model"] as? String == modele)
        for cle in ["stream", "think"] {
            let option = objet[cle] as! NSNumber
            precondition(CFGetTypeID(option) == CFBooleanGetTypeID() && !option.boolValue)
        }
        let options = objet["options"] as! JSON
        precondition(Set(options.keys) == ["temperature", "num_predict"])
        precondition(options["temperature"] as? Double == 0.2 && options["num_predict"] as? Int == 400)
        let messages = objet["messages"] as! [[String: String]]
        precondition(messages.count == 2 && messages[1] == ["role": "user", "content": question])
        precondition(Set(messages[0].keys) == ["role", "content"] && messages[0]["role"] == "system")
        let instruction = messages[0]["content"]!
        precondition(instruction.contains("français") && !instruction.contains(question))
        precondition(!String(decoding: data, as: UTF8.self).contains(marqueur))
    }

    private actor Simulation {
        let cas: Cas
        private(set) var compteur = 0

        init(_ cas: Cas) { self.cas = cas }

        func servir(_ engine: Engine, _ route: String, _ corps: Data?) throws -> Data {
            precondition(engine == .ollama)
            compteur += 1
            precondition(compteur <= cas.attendu.1, "Appel hors scénario")
            let objet: JSON
            switch (compteur, route) {
            case (1, "/api/ps"):
                precondition(corps == nil)
                objet = inventaire()
            case (2, "/api/show"):
                let demande = try JSONSerialization.jsonObject(with: corps!) as! [String: String]
                precondition(demande == ["model": cas.modele])
                objet = fiche(cas)
            case (3, "/api/chat"):
                try verifierCorps(corps!, modele: cas.modele)
                objet = reponse(cas)
            default: preconditionFailure("Route ou ordre inattendu")
            }
            return try JSONSerialization.data(withJSONObject: objet)
        }
    }

    static func main() async throws {
        let lecture = Simulation(.qwenLocal)
        let client = Providers { try await lecture.servir($0, $1, $2) }
        let ids = try await client.models(.ollama)
        precondition(ids == [qwen, mistral, alias])
        for cas in Cas.allCases {
            let simulation = Simulation(cas)
            let service = Providers { try await simulation.servir($0, $1, $2) }
            do {
                let sortie = try await service.advise(.ollama, model: cas.modele, prompt: question)
                precondition(cas.attendu.0 == nil && sortie == conseil, "Réponse inattendue pour \(cas)")
            } catch {
                guard let erreur = error as? BridgeFailure, erreur == cas.attendu.0 else {
                    preconditionFailure("Échec inattendu pour \(cas)")
                }
            }
            let appels = await simulation.compteur
            precondition(appels == cas.attendu.1, "Séquence incomplète pour \(cas)")
        }
        print("Ollama · \(Cas.allCases.count + 1) scénarios JSON en mémoire réussis, sans moteur.")
    }
}
