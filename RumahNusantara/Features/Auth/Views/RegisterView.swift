import SwiftUI

struct RegisterView: View {
    @Environment(SessionStore.self) private var session
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = RegisterViewModel()

    var body: some View {
        @Bindable var vm = viewModel

        AuthScaffold {
            HStack {
                Button { dismiss() } label: {
                    Label("Masuk", systemImage: "chevron.left")
                }
                .buttonStyle(.pixel(.sky, expands: false))
                Spacer()
            }

            AuthHero(
                title: "Buat akun Wanderer-mu",
                subtitle: "Simpan sesi dan siapkan petualanganmu menjelajahi daerah antimainstream."
            )

            PixelDialogBox(title: "Daftar") {
                PixelTextField(
                    title: "Nama",
                    placeholder: "Nama panggilanmu",
                    text: $vm.name,
                    contentType: .name,
                    capitalization: .words,
                    error: vm.nameError
                )

                PixelTextField(
                    title: "Email",
                    placeholder: "nama@email.com",
                    text: $vm.email,
                    keyboard: .emailAddress,
                    contentType: .emailAddress,
                    error: vm.emailError
                )

                VStack(alignment: .leading, spacing: Spacing.xs) {
                    PixelTextField(
                        title: "Kata sandi",
                        placeholder: "Minimal 8 karakter",
                        text: $vm.password,
                        isSecure: true,
                        contentType: .newPassword,
                        error: vm.passwordError
                    )
                    PixelProgressBar(value: vm.strengthScore, total: PasswordStrength.maxScore, fill: PixelPalette.sage)
                    Text("Kekuatan: \(PasswordStrength.label(for: vm.strengthScore))")
                        .pixelText(.labelSm, color: PixelPalette.muted)
                }

                PixelTextField(
                    title: "Ulangi kata sandi",
                    placeholder: "Ketik ulang kata sandi",
                    text: $vm.confirmation,
                    isSecure: true,
                    contentType: .newPassword,
                    error: vm.confirmationError
                )
                .submitLabel(.go)
                .onSubmit(submit)

                if let message = vm.formError {
                    PixelBanner(message: message)
                }

                Button(action: submit) {
                    Text(vm.isLoading ? "Memuat..." : "Buat akun & mulai")
                }
                .buttonStyle(.pixel(.primary))
                .disabled(vm.isLoading)
            }
        }
    }

    private func submit() {
        Task { await viewModel.submit(using: session) }
    }
}

#Preview {
    NavigationStack { RegisterView() }
        .environment(SessionStore.preview())
}
