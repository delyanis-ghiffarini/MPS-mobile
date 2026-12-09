import XCTest
@testable import RumahNusantara

@MainActor
final class BookmarkTests: XCTestCase {
    func testToggleAndPersistence() {
        let id = UUID()
        let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
        let store = BookmarkStore(userID: id, defaults: defaults)
        store.toggle("danau-sentani")
        XCTAssertTrue(store.isBookmarked("danau-sentani"))
        XCTAssertTrue(BookmarkStore(userID: id, defaults: defaults).isBookmarked("danau-sentani"))
        store.toggle("danau-sentani")
        XCTAssertFalse(store.isBookmarked("danau-sentani"))
    }

    func testAccountsDoNotShareBookmarks() {
        let defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")!
        BookmarkStore(userID: UUID(), defaults: defaults).toggle("banda-neira")
        XCTAssertTrue(BookmarkStore(userID: UUID(), defaults: defaults).bookmarks.isEmpty)
    }
}
