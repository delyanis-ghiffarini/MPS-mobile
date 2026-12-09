import Foundation
import Observation

/// Bookmark destinasi milik satu akun, disimpan di UserDefaults (sesuai rencana teknologi).
@MainActor
@Observable
final class BookmarkStore {
    private(set) var bookmarks: [String] = []     // destinationID, urutan = urutan disimpan

    private let defaults: UserDefaults
    private let key: String

    init(userID: UUID, defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.key = "bookmarks.v1.\(userID.uuidString)"
        bookmarks = defaults.stringArray(forKey: key) ?? []
    }

    func isBookmarked(_ id: String) -> Bool { bookmarks.contains(id) }

    func toggle(_ id: String) {
        if let index = bookmarks.firstIndex(of: id) { bookmarks.remove(at: index) } else { bookmarks.append(id) }
        defaults.set(bookmarks, forKey: key)
    }
}
