import Foundation
import CFNetwork

// Aucun service ne doit être lancé. Le protocole accepte uniquement un schéma
// sans transport réseau. Même en cas de panne du test, aucun port n'est visé.
private class Simulated: URLProtocol, @unchecked Sendable {
    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "raccord-test"
    }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}
    func reply(_ code: Int, headers: [String: String] = [:], chunks: [Data] = []) {
        precondition(request.url?.scheme == "raccord-test")
        let response = HTTPURLResponse(url: request.url!, statusCode: code,
                                      httpVersion: "HTTP/1.1", headerFields: headers)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        for chunk in chunks { client?.urlProtocol(self, didLoad: chunk) }
        client?.urlProtocolDidFinishLoading(self)
    }
    override func startLoading() { reply(200, chunks: [Data([1]), Data([2])]) }
}
private final class Blocked: Simulated, @unchecked Sendable {
    override func startLoading() { reply(401, chunks: [Data("Texte à ne pas renvoyer".utf8)]) }
}
private final class Moved: Simulated, @unchecked Sendable {
    override func startLoading() { reply(302, headers: ["Location":"raccord-test://interdit/"]) }
}
private final class Empty: Simulated, @unchecked Sendable {
    override func startLoading() { reply(204) }
}
private final class Long: Simulated, @unchecked Sendable {
    override func startLoading() { reply(200, headers:["Content-Length": "\(Loopback.responseLimit + 1)"]) }
}
private final class Streamed: Simulated, @unchecked Sendable {
    override func startLoading() { reply(200, chunks: [Data(count: Loopback.responseLimit), Data([42])]) }
}
private final class Offline: Simulated, @unchecked Sendable {
    override func startLoading() { client?.urlProtocol(self, didFailWithError: URLError(.cannotConnectToHost)) }
}
private final class Late: Simulated, @unchecked Sendable {
    override func startLoading() { client?.urlProtocol(self, didFailWithError: URLError(.timedOut)) }
}
private final class Pending: Simulated, @unchecked Sendable {
    override func startLoading() {}
}

@main
struct LoopbackTests {
    static func main() async throws {
        let json = Data("{}".utf8)
        let allowed: [(Engine, String, Data?, Int, Double)] = [
            (.lmStudio, "/api/v1/models", nil, 1234, 10),
            (.lmStudio, "/v1/chat/completions", json, 1234, 90),
            (.ollama, "/api/ps", nil, 11434, 10),
            (.ollama, "/api/show", json, 11434, 10),
            (.ollama, "/api/chat", json, 11434, 90)
        ]
        for (engine, path, body, port, delay) in allowed {
            let r = try Loopback.request(engine, path: path, body: body)
            precondition(r.url?.absoluteString == "http://127.0.0.1:\(port)" + path)
            precondition(r.httpMethod == (body == nil ? "GET" : "POST") && r.httpBody == body)
            precondition(!r.httpShouldHandleCookies && r.timeoutInterval == delay)
            for key in ["Authorization", "Proxy-Authorization", "Cookie", "Referer"] {
                precondition(r.value(forHTTPHeaderField: key) == nil)
            }
            let wrong = try? Loopback.request(engine, path: path, body: body == nil ? json : nil)
            precondition(wrong == nil)
        }
        for path in ["/api/chat", "/api/ps", "//test", "/api/v1/models?x=", "http://example.invalid",
                     "/api/v1/models/", "/api/../api/v1/models", "/api/v1/models\n"] {
            let invalid = try? Loopback.request(.lmStudio, path: path, body: nil)
            precondition(invalid == nil)
        }
        do {
            _ = try Loopback.request(.ollama, path: "/api/chat", body: Data(count: Loopback.requestLimit + 1))
            preconditionFailure("Requête trop grande acceptée")
        } catch BridgeFailure.tooLarge {}
        let c = Loopback.configuration(timeout: 10)
        precondition(c.urlCache == nil && c.urlCredentialStorage == nil && c.httpCookieStorage == nil)
        precondition(c.timeoutIntervalForResource == 10 && c.timeoutIntervalForRequest == 10)
        for key in [kCFNetworkProxiesHTTPEnable, kCFNetworkProxiesHTTPSEnable,
                    kCFNetworkProxiesSOCKSEnable, kCFNetworkProxiesProxyAutoConfigEnable,
                    kCFNetworkProxiesProxyAutoDiscoveryEnable] {
            precondition(c.connectionProxyDictionary?[key as String] as? Int == 0)
        }
        let bytes = try await Loopback.exchange(.ollama, path: "/api/ps", body: nil, mock: Simulated.self)
        precondition(bytes == Data([1, 2]))
        let rejects: [(URLProtocol.Type, BridgeFailure)] = [
            (Blocked.self, .unauthorized), (Moved.self, .rejected), (Empty.self, .emptyReply),
            (Long.self, .tooLarge), (Streamed.self, .tooLarge), (Offline.self, .offline), (Late.self, .timeout)
        ]
        for (mock, failure) in rejects {
            do {
                _ = try await Loopback.exchange(.lmStudio, path: "/api/v1/models", body: nil, mock: mock)
                preconditionFailure("Échec attendu")
            } catch let error as BridgeFailure { precondition(error == failure, "Cas \(failure) reçu \(error)") }
        }
        let task = Task {
            try await Loopback.exchange(.ollama, path: "/api/chat", body: json, mock: Pending.self)
        }
        try await Task.sleep(nanoseconds: 20_000_000)
        task.cancel()
        do {
            _ = try await task.value
            preconditionFailure("Annulation ignorée")
        } catch BridgeFailure.cancelled {}
        print("Transport simulé · 5 routes validées, 9 scénarios de réponse. Aucun port sollicité.")
    }
}
