import Observation

/// Status login yang diamati seluruh layar (`@Observable`, iOS 17).
@MainActor
@Observable
final class SessionStore {
    private(set) var currentUser: User?
    var isAuthenticated: Bool { currentUser != nil }

    @ObservationIgnored private let auth: AuthService

    init(auth: AuthService = LocalAuthService()) {
        self.auth = auth
        self.currentUser = auth.restoreSession()
    }

    func login(email: String, password: String) async throws {
        currentUser = try await auth.login(email: email, password: password)
    }

    /// Sesuai flowchart: daftar berhasil → langsung masuk (tanpa kembali ke Login).
    func register(name: String, email: String, password: String) async throws {
        currentUser = try await auth.register(name: name, email: email, password: password)
    }

    func logout() {
        auth.logout()
        currentUser = nil
    }

    /// Store in-memory untuk #Preview dan test UI.
    static func preview(loggedIn: Bool = false) -> SessionStore {
        let store = SessionStore(auth: LocalAuthService(storage: InMemorySecureStorage(), iterations: 1_000))
        if loggedIn { store.currentUser = User(id: UUID(), name: "Dewi Lestari", email: "dewi@contoh.id") }
        return store
    }
}
