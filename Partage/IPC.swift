import Foundation

@objc(RaccordInference)
protocol Inference: NSObjectProtocol {
    func run(_ input: Data, withReply reply: @escaping (Data) -> Void)
}

struct EngineRequest: Codable, Sendable {
    static let service = "local.raccord.reperage.Moteur"
    enum Operation: Codable, Sendable {
        case list
        case compare(model: String, brief: ComparisonBrief)
    }
    let engine: Engine
    let operation: Operation
}

enum EngineReply: Codable, Sendable, Equatable {
    case models([String])
    case answer(String)
    case failure(BridgeFailure)

    var bytes: Data {
        guard let data = try? JSONEncoder().encode(self), data.count <= 256 * 1024 else {
            return (try? JSONEncoder().encode(Self.failure(.tooLarge))) ?? Data()
        }
        return data
    }
    static func read(_ bytes: Data) -> Self {
        guard bytes.count <= 256 * 1024 else { return .failure(.tooLarge) }
        return (try? JSONDecoder().decode(Self.self, from: bytes)) ?? .failure(.invalid)
    }
}
