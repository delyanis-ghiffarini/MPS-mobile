import XCTest
@testable import RumahNusantara

final class LocalAuthServiceTests: XCTestCase {
    private func makeService() -> LocalAuthService {
        LocalAuthService(storage: InMemorySecureStorage(), iterations: 1_000)
    }

    func testRegisterStartsSessionAndLoginWorks() async throws {
        let service = makeService()
        let user = try await service.register(name: "Dewi Lestari", email: "Dewi@Contoh.id", password: "rahasia123")
        XCTAssertEqual(user.email, "dewi@contoh.id")
        XCTAssertEqual(service.restoreSession(), user)

        service.logout()
        XCTAssertNil(service.restoreSession())

        let loggedIn = try await service.login(email: " dewi@contoh.id ", password: "rahasia123")
        XCTAssertEqual(loggedIn.id, user.id)
    }

    func testDuplicateEmailIsRejected() async throws {
        let service = makeService()
        _ = try await service.register(name: "Dewi", email: "dewi@contoh.id", password: "rahasia123")
        do {
            _ = try await service.register(name: "Lain", email: "DEWI@contoh.id", password: "rahasia456")
            XCTFail("Seharusnya gagal")
        } catch {
            XCTAssertEqual(error as? AuthError, .emailAlreadyRegistered)
        }
    }

    func testWrongPasswordAndUnknownEmailGiveSameError() async throws {
        let service = makeService()
        _ = try await service.register(name: "Dewi", email: "dewi@contoh.id", password: "rahasia123")
        for (email, password) in [("dewi@contoh.id", "salah-banget"), ("tidak@ada.id", "rahasia123")] {
            do {
                _ = try await service.login(email: email, password: password)
                XCTFail("Seharusnya gagal")
            } catch {
                XCTAssertEqual(error as? AuthError, .invalidCredentials)
            }
        }
    }

    func testPasswordIsNotStoredInPlainText() async throws {
        let storage = InMemorySecureStorage()
        let service = LocalAuthService(storage: storage, iterations: 1_000)
        _ = try await service.register(name: "Dewi", email: "dewi@contoh.id", password: "rahasia123")
        let raw = String(decoding: storage.read("accounts.v1") ?? Data(), as: UTF8.self)
        XCTAssertFalse(raw.contains("rahasia123"))
    }
}
