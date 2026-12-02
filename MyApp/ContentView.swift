import SwiftUI
import Playgrounds

struct ContentView: View {
@Environment(SessionStore.self) private var session

    var body: some View {
        Group {
            if session.isAuthenticated {
                HomeView()
            } else {
                AuthFlowView()
            }
        }
        .animation(.easeInOut(duration: 0.2), value: session.isAuthenticated)
    }
}

#Preview("Belum login"){
    ContentView().environment(SessionStore.preview())
}


#Preview("Sudah login") {
    ContentView().environment(SessionStore.preview(loggedIn: true))
}

#Playground {
    _ = 1 + 2
}
