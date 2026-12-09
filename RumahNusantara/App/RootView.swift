import SwiftUI

/// Gerbang utama sesuai flowchart: belum login → alur Login/Daftar, sudah login → Peta (Home).
struct RootView: View {
    @Environment(SessionStore.self) private var session

    var body: some View {
        Group {
            if let user = session.currentUser {
                MainTabView(userID: user.id)
                    .id(user.id)   // akun berganti → koleksi dimuat ulang
            } else {
                AuthFlowView()
            }
        }
        .animation(.easeInOut(duration: 0.2), value: session.isAuthenticated)
    }
}

#Preview("Belum login") {
    RootView().environment(SessionStore.preview())
}

#Preview("Sudah login") {
    RootView().environment(SessionStore.preview(loggedIn: true))
}
