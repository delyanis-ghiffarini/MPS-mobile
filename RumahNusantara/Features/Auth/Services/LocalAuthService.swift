import Foundation

/// Akun lokal: daftar akun (nama, email, salt, hash PBKDF2) disimpan di Keychain.
/// Kata sandi tidak pernah disimpan dalam bentuk asli.
final class LocalAuthService: AuthService, @unchecked Sendable {
    private struct StoredAccount: Codable {
        let id: UUID
        var name: String
        let email: String
        let salt: Data
        let hash: Data
        let iterations: Int

        var user: User { User(id: id, name: name, email: email) }
    }

    private enum Key {
        static let accounts = "accounts.v1"
        static let session = "session.userID"
    }

    private let storage: SecureStorage
    private let iterations: Int
    private let lock = NSLock()

    init(storage: SecureStorage = KeychainStorage(), iterations: Int = PasswordHasher.defaultIterations) {
        self.storage = storage
        self.iterations = iterations
    }

    // MARK: AuthService

    func register(name: String, email: String, password: String) async throws -> User {
        try registerSync(name: name, email: email, password: password)
    }

    func login(email: String, password: String) async throws -> User {
        try loginSync(email: email, password: password)
    }

    func restoreSession() -> User? {
        lock.lock(); defer { lock.unlock() }
        guard
            let data = storage.read(Key.session),
            let idString = String(data: data, encoding: .utf8),
            let id = UUID(uuidString: idString)
        else { return nil }
        return (try? loadAccounts())?.first { $0.id == id }?.user
    }

    func logout() {
        lock.lock(); defer { lock.unlock() }
        storage.delete(Key.session)
    }

    // MARK: Implementasi sinkron (dikunci agar aman dipanggil dari mana saja)

    private func registerSync(name: String, email: String, password: String) throws -> User {
        lock.lock(); defer { lock.unlock() }

        let cleanEmail = InputValidator.normalizedEmail(email)
        var accounts = try loadAccounts()
        guard !accounts.contains(where: { $0.email == cleanEmail }) else {
            throw AuthError.emailAlreadyRegistered
        }

        let salt = PasswordHasher.randomSalt()
        let account = StoredAccount(
            id: UUID(),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            email: cleanEmail,
            salt: salt,
            hash: PasswordHasher.hash(password: password, salt: salt, iterations: iterations),
            iterations: iterations
        )
        accounts.append(account)
        try saveAccounts(accounts)
        try startSession(for: account)
        return account.user
    }

    private func loginSync(email: String, password: String) throws -> User {
        lock.lock(); defer { lock.unlock() }

        let cleanEmail = InputValidator.normalizedEmail(email)
        let accounts = try loadAccounts()
        guard let account = accounts.first(where: { $0.email == cleanEmail }) else {
            // Tetap hitung hash agar waktu respons tidak membocorkan apakah email terdaftar.
            _ = PasswordHasher.hash(password: password, salt: Data(repeating: 0, count: 16), iterations: iterations)
            throw AuthError.invalidCredentials
        }
        let candidate = PasswordHasher.hash(password: password, salt: account.salt, iterations: account.iterations)
        guard PasswordHasher.constantTimeEquals(candidate, account.hash) else {
            throw AuthError.invalidCredentials
        }
        try startSession(for: account)
        return account.user
    }

    // MARK: Penyimpanan

    private func loadAccounts() throws -> [StoredAccount] {
        guard let data = storage.read(Key.accounts) else { return [] }
        do { return try JSONDecoder().decode([StoredAccount].self, from: data) }
        catch { throw AuthError.storageFailure }
    }

    private func saveAccounts(_ accounts: [StoredAccount]) throws {
        do { try storage.write(try JSONEncoder().encode(accounts), for: Key.accounts) }
        catch { throw AuthError.storageFailure }
    }

    private func startSession(for account: StoredAccount) throws {
        do { try storage.write(Data(account.id.uuidString.utf8), for: Key.session) }
        catch { throw AuthError.storageFailure }
    }
}
