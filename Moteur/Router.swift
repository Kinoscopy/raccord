import Foundation

struct Router: Sendable {
    let send: @Sendable (Engine, String, Data?) async throws -> Data
    func handle(_ input: Data) async -> EngineReply {
        guard input.count <= 8192,
              let request = try? JSONDecoder().decode(EngineRequest.self, from: input)
        else { return .failure(.invalid) }
        let provider = Providers(send: send)
        do {
            try Task.checkCancellation()
            switch request.operation {
            case .list:
                return .models(try await provider.models(request.engine))
            case .compare(let model, let brief):
                guard !model.isEmpty, model.utf8.count <= 1024, let prompt = brief.text else {
                    return .failure(.invalid)
                }
                return .answer(try await provider.advise(request.engine, model: model, prompt: prompt))
            }
        } catch let failure as BridgeFailure {
            return .failure(failure)
        } catch is CancellationError {
            return .failure(.cancelled)
        } catch {
            return .failure(.unavailable)
        }
    }
}
