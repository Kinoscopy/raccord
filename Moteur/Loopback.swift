import Foundation
import CFNetwork

/// Aucune URL ni aucun en-tête ne proviennent d'un projet ou d'un modèle.
struct Loopback {
    static let responseLimit = 4 * 1024 * 1024
    static let requestLimit = 1024 * 1024

    static func send(_ engine: Engine, path: String, body: Data?) async throws -> Data {
        try await exchange(engine, path: path, body: body, mock: nil)
    }

    static func request(_ engine: Engine, path: String, body: Data?) throws -> URLRequest {
        let port: Int
        let timeout: TimeInterval
        switch (engine, path, body != nil) {
        case (.lmStudio, "/api/v1/models", false): port = 1234; timeout = 10
        case (.lmStudio, "/v1/chat/completions", true): port = 1234; timeout = 90
        case (.ollama, "/api/ps", false), (.ollama, "/api/show", true): port = 11434; timeout = 10
        case (.ollama, "/api/chat", true): port = 11434; timeout = 90
        default: throw BridgeFailure.invalid
        }
        guard let url = URL(string: "http://127.0.0.1:\(port)" + path) else { throw BridgeFailure.invalid }
        var result = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalAndRemoteCacheData,
                                timeoutInterval: timeout)
        result.httpMethod = body == nil ? "GET" : "POST"
        result.httpShouldHandleCookies = false
        result.setValue("application/json", forHTTPHeaderField: "Accept")
        result.setValue("identity", forHTTPHeaderField: "Accept-Encoding")
        result.setValue("Raccord", forHTTPHeaderField: "User-Agent")
        if let body {
            guard body.count <= requestLimit else { throw BridgeFailure.tooLarge }
            guard !body.isEmpty else { throw BridgeFailure.invalid }
            result.setValue("application/json", forHTTPHeaderField: "Content-Type")
            result.httpBody = body
        }
        return result
    }

    static func configuration(timeout: TimeInterval) -> URLSessionConfiguration {
        let config = URLSessionConfiguration.ephemeral
        config.urlCache = nil
        config.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        config.urlCredentialStorage = nil
        config.httpCookieStorage = nil
        config.httpShouldSetCookies = false
        config.httpCookieAcceptPolicy = .never
        config.waitsForConnectivity = false
        config.timeoutIntervalForRequest = timeout
        config.timeoutIntervalForResource = timeout
        config.connectionProxyDictionary = [
            kCFNetworkProxiesHTTPEnable as String: 0,
            kCFNetworkProxiesHTTPSEnable as String: 0,
            kCFNetworkProxiesSOCKSEnable as String: 0,
            kCFNetworkProxiesProxyAutoConfigEnable as String: 0,
            kCFNetworkProxiesProxyAutoDiscoveryEnable as String: 0,
            kCFNetworkProxiesExceptionsList as String: ["127.0.0.1"]
        ]
        return config
    }

    // Le seul substitut prévu pour les essais est un URLProtocol en mémoire.
    static func exchange(_ engine: Engine, path: String, body: Data?,
                         mock: URLProtocol.Type?) async throws -> Data {
        guard !Task.isCancelled else { throw BridgeFailure.cancelled }
        var query = try request(engine, path: path, body: body)
        let config = configuration(timeout: query.timeoutInterval)
        if let mock {
            // Le schéma d'essai ne peut jamais atteindre un port HTTP, même si
            // le protocole de substitution oublie d'intercepter la requête.
            config.protocolClasses = [mock]
            query.url = URL(string: "raccord-test://simulation" + path)
        }
        let (events, continuation) = AsyncStream<Result<Data, BridgeFailure>>.makeStream()
        let receiver = Receiver(query.url, continuation)
        let session = URLSession(configuration: config, delegate: receiver, delegateQueue: nil)
        defer { session.invalidateAndCancel() }
        return try await withTaskCancellationHandler {
            guard !Task.isCancelled else { throw BridgeFailure.cancelled }
            session.dataTask(with: query).resume()
            for await result in events {
                guard !Task.isCancelled else { throw BridgeFailure.cancelled }
                return try result.get()
            }
            throw BridgeFailure.cancelled
        } onCancel: {
            continuation.finish()
            session.invalidateAndCancel()
        }
    }

    // URLSession utilise une file de délégation série quand delegateQueue vaut nil.
    // Les seuls changements du tampon et de l'état ont lieu sur cette file.
    private final class Receiver: NSObject, URLSessionDataDelegate, @unchecked Sendable {
        private let expected: URL?
        private let result: AsyncStream<Result<Data, BridgeFailure>>.Continuation
        private var bytes = Data()
        private var accepted = false
        private var finished = false

        init(_ url: URL?, _ result: AsyncStream<Result<Data, BridgeFailure>>.Continuation) {
            expected = url
            self.result = result
        }

        private func finish(_ value: Result<Data, BridgeFailure>) {
            guard !finished else { return }
            finished = true
            result.yield(value)
            result.finish()
        }

        func urlSession(_ session: URLSession, task: URLSessionTask,
                        willPerformHTTPRedirection response: HTTPURLResponse,
                        newRequest request: URLRequest,
                        completionHandler: @escaping (URLRequest?) -> Void) {
            finish(.failure(.rejected))
            completionHandler(nil)
        }

        func urlSession(_ session: URLSession, task: URLSessionTask,
                        didReceive challenge: URLAuthenticationChallenge,
                        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
            finish(.failure(.unauthorized))
            completionHandler(.cancelAuthenticationChallenge, nil)
        }

        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask,
                        didReceive response: URLResponse,
                        completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
            guard !finished, !accepted, response.url == expected,
                  let http = response as? HTTPURLResponse else {
                finish(.failure(.invalid))
                completionHandler(.cancel)
                return
            }
            let failure: BridgeFailure?
            switch http.statusCode {
            case 200...299:
                failure = http.expectedContentLength > Int64(Loopback.responseLimit) ? .tooLarge : nil
            case 401, 403, 407: failure = .unauthorized
            case 404, 405, 501: failure = .incompatible
            case 408, 504: failure = .timeout
            case 413: failure = .tooLarge
            case 429, 502, 503: failure = .unavailable
            default: failure = .rejected
            }
            if let failure {
                finish(.failure(failure))
                completionHandler(.cancel)
            } else {
                accepted = true
                completionHandler(.allow)
            }
        }

        func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
            guard !finished, accepted else { return }
            guard data.count <= Loopback.responseLimit - bytes.count else {
                finish(.failure(.tooLarge))
                dataTask.cancel()
                return
            }
            bytes.append(data)
        }

        func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
            guard !finished else { return }
            if let error {
                switch (error as? URLError)?.code {
                case .timedOut: finish(.failure(.timeout))
                case .cancelled: finish(.failure(.cancelled))
                case .userAuthenticationRequired: finish(.failure(.unauthorized))
                case .cannotConnectToHost, .networkConnectionLost, .notConnectedToInternet,
                     .cannotFindHost: finish(.failure(.offline))
                default: finish(.failure(.unavailable))
                }
            } else if !accepted {
                finish(.failure(.invalid))
            } else if bytes.isEmpty {
                finish(.failure(.emptyReply))
            } else {
                finish(.success(bytes))
            }
        }
    }
}
