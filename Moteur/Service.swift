import Foundation

@main
struct Service {
    static let delegate = ListenerDelegate(router: Router { engine, path, body in
        try await Loopback.send(engine, path: path, body: body)
    })
    static func main() {
        let listener = NSXPCListener.service()
        listener.delegate = delegate
        listener.resume()
    }
}
