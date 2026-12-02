import SwiftUI

@main struct MyApp: App {
    @State private var session: SessionStore

    init() {
        FontRegistrar.registerBundledFonts()
        _session = State(initialValue: SessionStore())
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
            .environment(session)
            .preferredColorScheme(.light)
        }
    }
}
