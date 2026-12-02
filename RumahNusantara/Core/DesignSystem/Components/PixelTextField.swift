import SwiftUI

/// Input 0px radius, border 2px, bevel inset `#DDDAD0`, placeholder `#8A7B70`.
struct PixelTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var isSecure = false
    var keyboard: UIKeyboardType = .default
    var contentType: UITextContentType? = nil
    var capitalization: TextInputAutocapitalization = .never
    var error: String? = nil

    @State private var isRevealed = false
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title).pixelText(.labelMd)

            HStack(spacing: Spacing.xs) {
                field
                if isSecure {
                    Button { isRevealed.toggle() } label: {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                            .foregroundStyle(PixelPalette.ink)
                            .frame(width: 32, height: 32)
                    }
                    .accessibilityLabel(isRevealed ? "Sembunyikan kata sandi" : "Tampilkan kata sandi")
                }
            }
            .padding(.horizontal, Spacing.sm)
            .frame(minHeight: 48)
            .background(PixelPalette.white)
            .overlay(alignment: .top) { Rectangle().fill(PixelPalette.bevel).frame(height: 2) }
            .overlay(alignment: .leading) { Rectangle().fill(PixelPalette.bevel).frame(width: 2) }
            .overlay(
                Rectangle().strokeBorder(error == nil ? PixelPalette.ink : PixelPalette.error, lineWidth: 2)
            )
            .background(
                Rectangle()
                    .fill(PixelPalette.sky)
                    .offset(x: 3, y: 3)
                    .opacity(isFocused ? 1 : 0)
            )
            .padding(.trailing, 3)
            .padding(.bottom, 3)

            if let error {
                Text("! \(error)")
                    .pixelText(.bodySm, color: PixelPalette.error)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var field: some View {
        let prompt = Text(placeholder).foregroundColor(PixelPalette.muted)
        Group {
            if isSecure && !isRevealed {
                SecureField("", text: $text, prompt: prompt)
            } else {
                TextField("", text: $text, prompt: prompt)
            }
        }
        .pixelText(.bodyMd)
        .keyboardType(keyboard)
        .textContentType(contentType)
        .textInputAutocapitalization(capitalization)
        .autocorrectionDisabled()
        .focused($isFocused)
        .accessibilityLabel(title)
    }
}
