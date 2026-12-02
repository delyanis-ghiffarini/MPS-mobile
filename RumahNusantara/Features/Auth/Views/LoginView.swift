import SwiftUI

struct LoginView: View {
    @Environment(SessionStore.self) private var session
    @State private var viewModel = LoginViewModel()

    /// Dipanggil saat pengguna memilih "belum punya akun".
    let onShowRegister: () -> Void

    var body: some View {
        @Bindable var vm = viewModel

        AuthScaffold {
            AuthHero(
                title: "Selamat datang kembali, Wanderer!",
                subtitle: "Masuk untuk melanjutkan penjelajahan budaya dan wisata Nusantara."
            )

            PixelDialogBox(title: "Login") {
                PixelTextField(
                    title: "Email",
                    placeholder: "nama@email.com",
                    text: $vm.email,
                    keyboard: .emailAddress,
                    contentType: .emailAddress,
                    error: vm.emailError
                )
                .submitLabel(.next)

                PixelTextField(
                    title: "Kata sandi",
                    placeholder: "Minimal 8 karakter",
                    text: $vm.password,
                    isSecure: true,
                    contentType: .password,
                    error: vm.passwordError
                )
                .submitLabel(.go)
                .onSubmit(submit)

                if let message = vm.formError {
                    PixelBanner(message: message)
                }

                Button(action: submit) {
                    Text(vm.isLoading ? "Memuat..." : "Masuk")
                }
                .buttonStyle(.pixel(.primary))
                .disabled(vm.isLoading)
            }

            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("Belum punya akun?").pixelText(.bodyMd)
                Button(action: onShowRegister) { Text("Daftar akun baru") }
                    .buttonStyle(.pixel(.sky))
            }
        }
    }

    private func submit() {
        Task { await viewModel.submit(using: session) }
    }
}

#Preview {
    NavigationStack { LoginView(onShowRegister: {}) }
        .environment(SessionStore.preview())
}
