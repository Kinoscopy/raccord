import Foundation

/// One request per connection. Closing the sheet or changing the engine
/// invalidates that connection and cancels its URLSession task.
private final class Worker: NSObject, Inference, @unchecked Sendable {
    private let router: Router
    private let lock = NSLock()
    private var ended = false
    private var job: Task<Void, Never>?

    init(router: Router) { self.router = router }
    func run(_ input: Data, withReply reply: @escaping (Data) -> Void) {
        lock.lock()
        guard !ended, job == nil else {
            lock.unlock()
            reply(EngineReply.failure(.rejected).bytes)
            return
        }
        job = Task { [router] in
            let result = await router.handle(input)
            reply(result.bytes)
        }
        lock.unlock()
    }

    func close() {
        lock.lock()
        ended = true
        let pending = job
        job = nil
        lock.unlock()
        pending?.cancel()
    }
}

final class ListenerDelegate: NSObject, NSXPCListenerDelegate {
    let router: Router
    init(router: Router) { self.router = router }
    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection connection: NSXPCConnection) -> Bool {
        let worker = Worker(router: router)
        connection.exportedInterface = NSXPCInterface(with: Inference.self)
        connection.exportedObject = worker
        connection.interruptionHandler = { worker.close() }
        connection.invalidationHandler = { worker.close() }
        connection.resume()
        return true
    }
}
