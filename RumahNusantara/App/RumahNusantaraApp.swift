import SwiftUI

@main
struct RumahNusantaraApp: App {
    @State private var session: SessionStore

    init() {
        FontRegistrar.registerBundledFonts()
        _session = State(initialValue: SessionStore())
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(session)
                .preferredColorScheme(.light)   // palet krem hanya dirancang untuk mode terang
        }
    }
}
