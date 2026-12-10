import SwiftUI

@main
struct ApplyMateApp: App {
    @StateObject private var store: ApplicationStore

    init() {
        let container = AppContainer()
        _store = StateObject(wrappedValue: container.applicationStore)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
        }
    }
}
