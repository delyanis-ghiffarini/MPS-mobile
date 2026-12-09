import Foundation

/// Validasi input murni (tanpa UI) supaya mudah diuji. Mengembalikan pesan error atau `nil`.
enum InputValidator {
    static let minPasswordLength = 8

    static func normalizedEmail(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func validateName(_ value: String) -> String? {
        value.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 ? nil : "Nama minimal 2 karakter."
    }

    static func validateEmail(_ value: String) -> String? {
        let email = normalizedEmail(value)
        if email.isEmpty { return "Email wajib diisi." }
        let pattern = #"^[a-z0-9._%+\-]+@[a-z0-9\-]+(\.[a-z0-9\-]+)*\.[a-z]{2,}$"#
        return email.range(of: pattern, options: .regularExpression) == nil ? "Format email belum benar." : nil
    }

    static func validatePassword(_ value: String) -> String? {
        if value.isEmpty { return "Kata sandi wajib diisi." }
        return value.count >= minPasswordLength ? nil : "Kata sandi minimal \(minPasswordLength) karakter."
    }

    static func validateConfirmation(password: String, confirmation: String) -> String? {
        if confirmation.isEmpty { return "Ulangi kata sandi Anda." }
        return password == confirmation ? nil : "Kata sandi tidak sama."
    }
}
