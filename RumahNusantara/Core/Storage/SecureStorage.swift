import Foundation
import Security

/// Abstraksi penyimpanan aman. Produksi memakai Keychain; preview & unit test memakai versi in-memory.
protocol SecureStorage: AnyObject {
    func read(_ key: String) -> Data?
    func write(_ data: Data, for key: String) throws
    func delete(_ key: String)
}

struct KeychainError: Error, LocalizedError {
    let status: OSStatus
    var errorDescription: String? { "Keychain error (\(status))" }
}

final class KeychainStorage: SecureStorage {
    private let service: String

    init(service: String = Bundle.main.bundleIdentifier ?? "id.rumahnusantara.app") {
        self.service = service
    }

    private func baseQuery(_ key: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
    }

    func read(_ key: String) -> Data? {
        var query = baseQuery(key)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess else { return nil }
        return result as? Data
    }

    func write(_ data: Data, for key: String) throws {
        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        var status = SecItemUpdate(baseQuery(key) as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            let item = baseQuery(key).merging(attributes) { _, new in new }
            status = SecItemAdd(item as CFDictionary, nil)
        }
        guard status == errSecSuccess else { throw KeychainError(status: status) }
    }

    func delete(_ key: String) {
        SecItemDelete(baseQuery(key) as CFDictionary)
    }
}

final class InMemorySecureStorage: SecureStorage {
    private var store: [String: Data] = [:]
    private let lock = NSLock()

    func read(_ key: String) -> Data? {
        lock.lock(); defer { lock.unlock() }
        return store[key]
    }

    func write(_ data: Data, for key: String) throws {
        lock.lock(); defer { lock.unlock() }
        store[key] = data
    }

    func delete(_ key: String) {
        lock.lock(); defer { lock.unlock() }
        store[key] = nil
    }
}
