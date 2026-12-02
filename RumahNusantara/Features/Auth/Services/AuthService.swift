import Foundation

/// Kontrak autentikasi. Layar hanya tahu protokol ini, sehingga `LocalAuthService`
/// bisa diganti Supabase/Firebase (tahap 2) tanpa mengubah satu pun View.
protocol AuthService: Sendable {
    func register(name: String, email: String, password: String) async throws -> User
    func login(email: String, password: String) async throws -> User
    func restoreSession() -> User?
    func logout()
}
