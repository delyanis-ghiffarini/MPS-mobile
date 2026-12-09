import CommonCrypto
import Foundation
import Security

/// PBKDF2-HMAC-SHA256 dengan salt acak (sesuai tabel teknologi: CommonCrypto).
enum PasswordHasher {
    static let defaultIterations = 120_000

    static func randomSalt(length: Int = 16) -> Data {
        var bytes = [UInt8](repeating: 0, count: length)
        let status = SecRandomCopyBytes(kSecRandomDefault, length, &bytes)
        precondition(status == errSecSuccess, "Gagal membuat salt acak")
        return Data(bytes)
    }

    static func hash(
        password: String,
        salt: Data,
        iterations: Int = defaultIterations,
        keyLength: Int = 32
    ) -> Data {
        var derived = [UInt8](repeating: 0, count: keyLength)
        let saltBytes = [UInt8](salt)
        let status = CCKeyDerivationPBKDF(
            CCPBKDFAlgorithm(kCCPBKDF2),
            password, password.utf8.count,
            saltBytes, saltBytes.count,
            CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
            UInt32(iterations),
            &derived, keyLength
        )
        precondition(status == Int32(kCCSuccess), "PBKDF2 gagal")
        return Data(derived)
    }

    /// Perbandingan waktu-konstan supaya tidak bocor lewat timing.
    static func constantTimeEquals(_ a: Data, _ b: Data) -> Bool {
        guard a.count == b.count else { return false }
        var diff: UInt8 = 0
        for (x, y) in zip(a, b) { diff |= x ^ y }
        return diff == 0
    }
}
