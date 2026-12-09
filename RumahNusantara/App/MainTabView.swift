import SwiftUI

enum MainTab: Hashable { case explore, profile }

/// Kerangka utama setelah login: Explore (peta) + Profil (koleksi). Kedua tab tetap hidup agar
/// pulau terpilih dan posisi scroll tidak hilang saat berpindah tab.
struct MainTabView: View {
    @State private var tab: MainTab = .explore
    @State private var bookmarks: BookmarkStore

    init(userID: UUID) {
        _bookmarks = State(initialValue: BookmarkStore(userID: userID))
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                HomeView()
                    .opacity(tab == .explore ? 1 : 0)
                    .allowsHitTesting(tab == .explore)
                    .accessibilityHidden(tab != .explore)
                ProfileView()
                    .opacity(tab == .profile ? 1 : 0)
                    .allowsHitTesting(tab == .profile)
                    .accessibilityHidden(tab != .profile)
            }
            PixelTabBar(
                items: [
                    .init(tab: .explore, title: "Explore", symbol: "safari"),
                    .init(tab: .profile, title: "Profil", symbol: "person.crop.square")
                ],
                selection: $tab
            )
        }
        .environment(bookmarks)
    }
}
