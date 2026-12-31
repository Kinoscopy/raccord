import SwiftUI

extension Engine {
    var name: String { self == .lmStudio ? "LM Studio" : "Ollama" }
    var endpoint: String { self == .lmStudio ? "127.0.0.1:1234" : "127.0.0.1:11434" }
}

extension BridgeFailure {
    func message(for engine: Engine) -> String {
        switch self {
        case .offline: return "Serveur inaccessible. Vérifie que le serveur local de \(engine.name) est actif sur \(engine.endpoint)."
        case .unauthorized: return "Le serveur demande une autorisation. Raccord ne gère aucune clé. Tu peux continuer sans IA."
        case .rejected: return "Échange refusé. Utilise un modèle de conversation local, sans relais distant."
        case .timeout: return "Délai dépassé. Réessaie ou choisis un modèle plus léger."
        case .tooLarge: return "Réponse trop volumineuse. Essaie un autre modèle."
        case .unavailable: return "Connexion interrompue ou service indisponible. Réessaie dans un instant."
        case .cancelled: return "Demande annulée."
        case .invalid, .incompatible: return "Format ou modèle incompatible. Vérifie la version du serveur et le type de modèle."
        case .noModel: return "Aucun modèle compatible détecté. Charge un modèle de conversation local dans \(engine.name), puis actualise."
        case .changed: return "Le modèle a changé ou n’est plus chargé. Actualise la liste et choisis à nouveau."
        case .unsafeReply: return "Conseil écarté. La priorité et l’avertissement de Raccord restent inchangés."
        case .emptyReply: return "Aucun conseil lisible. Essaie un autre modèle de conversation."
        }
    }
}

@MainActor
final class LocalPanel: ObservableObject {
    enum Activity { case listing, comparing }
    @Published private(set) var engine = Engine.lmStudio
    @Published private(set) var models: [String] = []
    @Published private(set) var selected: String?
    @Published private(set) var answer: String?
    @Published private(set) var error: BridgeFailure?
    @Published private(set) var activity: Activity?
    private var current: UUID?
    private var cancel: Connector.Cancel?
    private let route: Connector.Route

    init(route: @escaping Connector.Route) { self.route = route }
    convenience init() { self.init(route: Connector.send) }

    func switchTo(_ engine: Engine) {
        guard engine != self.engine else { return }
        dismiss()
        self.engine = engine
        models = []
        selected = nil
    }
    func select(_ name: String) {
        guard models.contains(name), selected != name else { return }
        dismiss()
        selected = name
    }
    func stop() {
        current = nil
        let abort = cancel
        cancel = nil
        activity = nil
        abort?()
    }
    func dismiss() {
        stop()
        error = nil
        answer = nil
    }
    func reset() {
        dismiss()
        models = []
        selected = nil
        engine = .lmStudio
    }

    func refresh() { start(.list) }
    func advise(_ brief: ComparisonBrief) {
        guard let selected, models.contains(selected), brief.text != nil else { return }
        start(.compare(model: selected, brief: brief))
    }

    private func start(_ operation: EngineRequest.Operation) {
        guard activity == nil else { return }
        dismiss()
        let token = UUID()
        current = token
        if case .list = operation { activity = .listing } else { activity = .comparing }
        let abort = route(EngineRequest(engine: engine, operation: operation)) { [weak self] result in
            guard let self, self.current == token else { return }
            self.current = nil
            self.cancel = nil
            self.activity = nil
            switch (operation, result) {
            case (.list, .models(let list)):
                self.models = list
                if let name = self.selected, !list.contains(name) { self.selected = nil }
                if list.isEmpty { self.error = .noModel }
            case (.compare, .answer(let reply)):
                if Explanation.allowed(reply) { self.answer = reply }
                else { self.error = .unsafeReply }
            case (_, .failure(let failure)):
                if case .list = operation { self.models = []; self.selected = nil }
                if failure == .changed { self.models = []; self.selected = nil }
                self.error = failure
            default:
                self.error = .invalid
            }
        }
        // A test double or a failed setup can reply synchronously.
        if current == token { cancel = abort }
    }
}
