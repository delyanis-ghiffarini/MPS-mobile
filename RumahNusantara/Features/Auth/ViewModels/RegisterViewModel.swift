import Observation

@Observable
final class RegisterViewModel {
    var name = ""
    var email = ""
    var password = ""
    var confirmation = ""

    var nameError: String?
    var emailError: String?
    var passwordError: String?
    var confirmationError: String?
    var formError: String?
    var isLoading = false

    var strengthScore: Int { PasswordStrength.score(password) }

    @MainActor
    func submit(using session: SessionStore) async {
        formError = nil
        nameError = InputValidator.validateName(name)
        emailError = InputValidator.validateEmail(email)
        passwordError = InputValidator.validatePassword(password)
        confirmationError = InputValidator.validateConfirmation(password: password, confirmation: confirmation)
        guard [nameError, emailError, passwordError, confirmationError].allSatisfy({ $0 == nil }), !isLoading else { return }

        isLoading = true
        defer { isLoading = false }
        do {
            try await session.register(name: name, email: email, password: password)
        } catch {
            formError = error.localizedDescription
        }
    }
}
