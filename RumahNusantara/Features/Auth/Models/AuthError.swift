import Foundation

enum AuthError: LocalizedError, Equatable {
    case invalidCredentials
    case emailAlreadyRegistered
    case storageFailure

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: "Email atau kata sandi salah."
        case .emailAlreadyRegistered: "Email ini sudah terdaftar. Coba masuk."
        case .storageFailure: "Gagal menyimpan data akun di perangkat. Coba lagi."
        }
    }
}
