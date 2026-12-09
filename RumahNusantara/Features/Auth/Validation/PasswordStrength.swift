import Foundation

/// Skor 0...4 untuk bar kekuatan kata sandi (komponen XP bar).
enum PasswordStrength {
    static let maxScore = 4

    static func score(_ password: String) -> Int {
        var score = 0
        if password.count >= InputValidator.minPasswordLength { score += 1 }
        if password.contains(where: \.isLetter), password.contains(where: \.isNumber) { score += 1 }
        if password.contains(where: \.isUppercase), password.contains(where: \.isLowercase) { score += 1 }
        if password.contains(where: { !$0.isLetter && !$0.isNumber }) { score += 1 }
        return score
    }

    static func label(for score: Int) -> String {
        switch score {
        case 0: "Belum diisi"
        case 1: "Lemah"
        case 2: "Cukup"
        case 3: "Kuat"
        default: "Sangat kuat"
        }
    }
}
