import Foundation

/// One-shot connection owned by the UI's cancellation action.
@MainActor
final class Connector {
    typealias Callback = @MainActor (EngineReply) -> Void
    typealias Cancel = @MainActor () -> Void
    typealias Route = @MainActor (EngineRequest, @escaping Callback) -> Cancel

    private var connection: NSXPCConnection?
    private var callback: Callback?
    private var deadline: Task<Void, Never>?

    static func send(_ request: EngineRequest, reply: @escaping Callback) -> Cancel {
        let client = Connector()
        return client.start(request, via: NSXPCConnection(serviceName: EngineRequest.service), reply: reply)
    }

    func start(_ request: EngineRequest, via link: NSXPCConnection, reply: @escaping Callback) -> Cancel {
        connection = link
        callback = reply
        link.remoteObjectInterface = NSXPCInterface(with: Inference.self)
        link.invalidationHandler = { [weak self] in
            Task { @MainActor in self?.finish(.failure(.unavailable)) }
        }
        link.interruptionHandler = link.invalidationHandler
        link.resume()
        let proxy = link.remoteObjectProxyWithErrorHandler { [weak self] _ in
            Task { @MainActor in self?.finish(.failure(.unavailable)) }
        }
        guard let worker = proxy as? Inference, let data = try? JSONEncoder().encode(request) else {
            finish(.failure(.invalid))
            return {}
        }
        deadline = Task { [weak self] in
            let seconds = if case .list = request.operation { 15 } else { 120 }
            do { try await Task.sleep(for: .seconds(seconds)) } catch { return }
            self?.finish(.failure(.timeout))
        }
        worker.run(data) { [weak self] data in
            Task { @MainActor in self?.finish(EngineReply.read(data)) }
        }
        return { self.finish(.failure(.cancelled)) }
    }

    private func finish(_ result: EngineReply) {
        guard let complete = callback else { return }
        callback = nil
        deadline?.cancel()
        deadline = nil
        connection?.invalidate()
        connection = nil
        complete(result)
    }
}
