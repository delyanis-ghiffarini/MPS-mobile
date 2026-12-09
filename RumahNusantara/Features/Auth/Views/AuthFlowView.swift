import SwiftUI

enum AuthRoute: Hashable {
    case register
}

/// NavigationStack untuk Login ↔ Daftar.
struct AuthFlowView: View {
    @State private var path: [AuthRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            LoginView(onShowRegister: { path.append(.register) })
                .navigationDestination(for: AuthRoute.self) { route in
                    switch route {
                    case .register: RegisterView()
                    }
                }
        }
    }
}
