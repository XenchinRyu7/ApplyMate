import Foundation

@MainActor
final class AppContainer {
    let repository: ApplicationRepositoryProtocol
    let applicationStore: ApplicationStore

    init(repository: ApplicationRepositoryProtocol = JSONApplicationRepository()) {
        self.repository = repository
        self.applicationStore = ApplicationStore(repository: repository)
    }
}
