import XCTest
@testable import RumahNusantara

final class PasswordHasherTests: XCTestCase {
    func testSameInputProducesSameHash() {
        let salt = Data(repeating: 7, count: 16)
        let a = PasswordHasher.hash(password: "rahasia123", salt: salt, iterations: 1_000)
        let b = PasswordHasher.hash(password: "rahasia123", salt: salt, iterations: 1_000)
        XCTAssertEqual(a, b)
        XCTAssertEqual(a.count, 32)
    }

    func testDifferentSaltOrPasswordChangesHash() {
        let s1 = PasswordHasher.randomSalt(), s2 = PasswordHasher.randomSalt()
        XCTAssertNotEqual(s1, s2)
        XCTAssertNotEqual(
            PasswordHasher.hash(password: "x12345678", salt: s1, iterations: 1_000),
            PasswordHasher.hash(password: "x12345678", salt: s2, iterations: 1_000)
        )
        XCTAssertNotEqual(
            PasswordHasher.hash(password: "x12345678", salt: s1, iterations: 1_000),
            PasswordHasher.hash(password: "y12345678", salt: s1, iterations: 1_000)
        )
    }

    func testConstantTimeEquals() {
        XCTAssertTrue(PasswordHasher.constantTimeEquals(Data([1, 2, 3]), Data([1, 2, 3])))
        XCTAssertFalse(PasswordHasher.constantTimeEquals(Data([1, 2, 3]), Data([1, 2, 4])))
        XCTAssertFalse(PasswordHasher.constantTimeEquals(Data([1, 2]), Data([1, 2, 3])))
    }
}
