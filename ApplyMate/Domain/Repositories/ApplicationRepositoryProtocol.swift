import Foundation

struct ApplyMateSnapshot: Codable, Equatable {
    var version: Int = 1
    var preferences: ApplyMatePreferences
    var applications: [JobApplication]
}

protocol ApplicationRepositoryProtocol: Sendable {
    func load() -> ApplyMateSnapshot?
    @discardableResult
    func save(_ snapshot: ApplyMateSnapshot) -> Bool
}
