import SwiftUI

/// Profil sederhana: info akun, daftar bookmark, dan tombol keluar.
struct ProfileView: View {
    @Environment(SessionStore.self) private var session
    @Environment(BookmarkStore.self) private var bookmarks

    @State private var path: [String] = []          // destinationID
    @State private var isConfirmingLogout = false

    private var saved: [Destination] { bookmarks.bookmarks.compactMap(DestinationCatalog.destination(id:)) }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                PixelPalette.canvas.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.lg) {
                        Text("Profil").pixelText(.headlineMd)
                        accountCard
                        bookmarkSection
                        Button { isConfirmingLogout = true } label: { Label("Keluar", systemImage: "rectangle.portrait.and.arrow.right") }
                            .buttonStyle(.pixel(.peach))
                    }
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.lg)
                    .frame(maxWidth: 560)
                    .frame(maxWidth: .infinity)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: String.self) { id in
                if let destination = DestinationCatalog.destination(id: id) { DestinationDetailView(destination: destination) }
            }
            .confirmationDialog("Keluar dari akun?", isPresented: $isConfirmingLogout, titleVisibility: .visible) {
                Button("Keluar", role: .destructive) { session.logout() }
                Button("Batal", role: .cancel) {}
            }
        }
    }

    private var accountCard: some View {
        HStack(spacing: Spacing.md) {
            Text(String((session.currentUser?.firstName ?? "W").prefix(1)).uppercased())
                .pixelText(.headlineLg)
                .frame(width: 72, height: 72)
                .background(PixelPalette.yellow)
                .overlay(Rectangle().strokeBorder(PixelPalette.ink, lineWidth: 2))
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(session.currentUser?.name ?? "Wanderer").pixelText(.headlineMd).lineLimit(2)
                Text(session.currentUser?.email ?? "").pixelText(.bodySm, color: PixelPalette.muted)
                PixelBadge(text: "\(saved.count) bookmark", fill: PixelPalette.peach).padding(.top, Spacing.xxs)
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.md)
        .pixelFrame(fill: PixelPalette.panel, border: 3, shadow: 6)
    }

    private var bookmarkSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Label("Bookmark", systemImage: "bookmark").pixelText(.headlineSm)
            if saved.isEmpty {
                Text("Belum ada bookmark. Ketuk ikon hati di halaman destinasi untuk menyimpannya di sini.")
                    .pixelText(.bodyMd, color: PixelPalette.muted)
                    .pixelCard()
            } else {
                ForEach(saved) { destination in
                    BookmarkRow(
                        destination: destination,
                        fill: RegionCatalog.all.first { $0.id == destination.regionID }?.fill ?? PixelPalette.sage,
                        onOpen: { path.append(destination.id) },
                        onRemove: { bookmarks.toggle(destination.id) }
                    )
                }
            }
        }
    }
}

private struct BookmarkRow: View {
    let destination: Destination
    let fill: Color
    let onOpen: () -> Void
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Button(action: onOpen) {
                HStack(spacing: Spacing.sm) {
                    DestinationImage(destination: destination, fill: fill)
                        .frame(width: 72, height: 72)
                        .overlay(Rectangle().strokeBorder(PixelPalette.ink, lineWidth: 2))
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(destination.name).pixelText(.headlineSm).multilineTextAlignment(.leading)
                        Text(destination.location).pixelText(.bodySm, color: PixelPalette.muted).lineLimit(2).multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)

            Button(action: onRemove) {
                Image(systemName: "heart.fill").foregroundStyle(PixelPalette.ink).frame(width: 20, height: 20)
            }
            .buttonStyle(.pixel(.peach, expands: false))
            .accessibilityLabel("Hapus bookmark \(destination.name)")
        }
        .padding(Spacing.sm)
        .pixelFrame(fill: PixelPalette.panel, border: 2, shadow: 4)
    }
}

#Preview {
    ProfileView()
        .environment(SessionStore.preview(loggedIn: true))
        .environment(BookmarkStore(userID: UUID(), defaults: UserDefaults(suiteName: "preview") ?? .standard))
}
