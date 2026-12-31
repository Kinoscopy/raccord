import Foundation
enum Engine: String, Codable, CaseIterable, Sendable { case lmStudio, ollama }
enum BridgeFailure: String, Error, Codable, Sendable { case offline, unauthorized, invalid, rejected, timeout, tooLarge, unavailable, cancelled, incompatible, noModel, changed, emptyReply }
