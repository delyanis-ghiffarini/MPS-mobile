import Observation

@Observable
final class LoginViewModel {
    var email = ""
    var password = ""
    var emailError: String?
    var passwordError: String?
    var formError: String?
    var isLoading = false

    @MainActor
    func submit(using session: SessionStore) async {
        formError = nil
        emailError = InputValidator.validateEmail(email)
        passwordError = password.isEmpty ? "Kata sandi wajib diisi." : nil
        guard emailError == nil, passwordError == nil, !isLoading else { return }

        isLoading = true
        defer { isLoading = false }
        do {
            try await session.login(email: email, password: password)
        } catch {
            formError = error.localizedDescription
        }
    }
}
