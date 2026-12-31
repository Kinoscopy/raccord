import Foundation

/// A private, anonymous in-process XPC listener and a synthetic URL scheme.
/// No other processes, network services or user models are contacted.
private final class SimulatedEngine: URLProtocol, @unchecked Sendable {
    override class func canInit(with request: URLRequest) -> Bool { request.url?.scheme == "raccord-test" }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}
    override func startLoading() {
        let url = request.url!
        precondition(url.scheme == "raccord-test")
        let sample: String
        switch url.path {
        case "/api/v1/models":
            sample = #"{"models":[{"type":"llm","size_bytes":987654,"loaded_instances":[{"id":"qwen"}]}]}"#
        case "/api/ps":
            sample = #"{"models":[{"name":"mistral:latest","size":543210}]}"#
        case "/api/show":
            sample = #"{"capabilities":["completion"],"details":{"format":"gguf"}}"#
        case "/v1/chat/completions":
            sample = #"{"choices":[{"message":{"content":"Un dossier commun est un indice."}}]}"#
        case "/api/chat":
            sample = #"{"done":true,"message":{"content":"La durée peut aider à distinguer les prises."}}"#
        default: fatalError("Route inattendue")
        }
        let http = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: http, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(sample.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
}

@main
struct BridgeTests {
    @MainActor static func main() async throws {
        var passed = 0
        func check(_ ok: Bool) { precondition(ok, "Test \(passed + 1)"); passed += 1 }
        let router = Router { engine, path, body in
            if let body {
                let wire = String(decoding: body, as: UTF8.self)
                precondition(!["Voix", "Interview", "Mix", ".wav", "Volumes", "Ancien"].contains { wire.contains($0) })
                if path != "/api/show" {
                    precondition(wire.contains("Seul Raccord établit la priorité") && wire.contains("Un seul emplacement disponible"))
                    precondition(wire.contains("un contrôle pratique") && wire.contains("une seule phrase"))
                    precondition(!wire.contains("Les dossiers concordent, mais"))
                    precondition(!["P1","P2","dossiers concordants =","same","taken"].contains { wire.contains($0) })
                }
            }
            return try await Loopback.exchange(engine, path: path, body: body, mock: SimulatedEngine.self)
        }
        let invalid = await router.handle(Data([0]))
        check(invalid == .failure(.invalid))
        check(EngineReply.read(Data(count: 300 * 1024)) == .failure(.tooLarge))
        check(EngineReply.read(Data()) == .failure(.invalid))
        let brief = ComparisonBrief(clues: [.init(same: 1, taken: false), .init(same: 0, taken: false)])
        for clues in [[], [brief.clues[0]], Array(repeating: brief.clues[1], count: 25),
                      [.init(same: 33, taken: true), brief.clues[1]], [.init(same: -1, taken: false), brief.clues[0]]] {
            let bad = EngineRequest(engine: .ollama, operation: .compare(model: "mistral:latest", brief: ComparisonBrief(clues: clues)))
            let failure = await router.handle(try JSONEncoder().encode(bad))
            check(failure == .failure(.invalid))
        }
        let delegate = ListenerDelegate(router: router)
        let listener = NSXPCListener.anonymous()
        listener.delegate = delegate
        listener.resume()
        defer { listener.invalidate(); withExtendedLifetime(delegate) {} }
        let panel = LocalPanel { request, completion in
            Connector().start(request, via: NSXPCConnection(listenerEndpoint: listener.endpoint), reply: completion)
        }
        @MainActor func waitForResult() async throws {
            for _ in 0..<500 where panel.activity != nil {
                try await Task.sleep(for: .milliseconds(10))
            }
            check(panel.activity == nil && panel.error == nil)
        }
        for engine in Engine.allCases {
            panel.switchTo(engine)
            panel.refresh()
            try await waitForResult()
            let model = engine == .lmStudio ? "qwen" : "mistral:latest"
            check(panel.models == [model] && panel.selected == nil)
            panel.select(model)
            panel.advise(brief)
            try await waitForResult()
            check(panel.answer == (engine == .lmStudio ? "Un dossier commun est un indice." : "La durée peut aider à distinguer les prises."))
            panel.dismiss()
            check(panel.answer == nil)
        }
        print("\(passed) contrôles d’intégration XPC et HTTP simulé réussis.")
    }
}
