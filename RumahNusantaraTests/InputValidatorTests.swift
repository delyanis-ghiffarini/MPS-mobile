import XCTest
@testable import RumahNusantara

final class InputValidatorTests: XCTestCase {
    func testEmailValidation() {
        XCTAssertNil(InputValidator.validateEmail("dewi@contoh.id"))
        XCTAssertNil(InputValidator.validateEmail("  Dewi.L+trip@Contoh.co.id "))
        XCTAssertNotNil(InputValidator.validateEmail(""))
        XCTAssertNotNil(InputValidator.validateEmail("dewi@"))
        XCTAssertNotNil(InputValidator.validateEmail("dewi@contoh"))
        XCTAssertNotNil(InputValidator.validateEmail("dewi contoh@x.id"))
    }

    func testPasswordValidation() {
        XCTAssertNotNil(InputValidator.validatePassword(""))
        XCTAssertNotNil(InputValidator.validatePassword("short1"))
        XCTAssertNil(InputValidator.validatePassword("panjang123"))
    }

    func testConfirmationAndName() {
        XCTAssertNil(InputValidator.validateConfirmation(password: "abc12345", confirmation: "abc12345"))
        XCTAssertNotNil(InputValidator.validateConfirmation(password: "abc12345", confirmation: "abc12346"))
        XCTAssertNotNil(InputValidator.validateName(" a "))
        XCTAssertNil(InputValidator.validateName("Dewi"))
    }

    func testPasswordStrengthScore() {
        XCTAssertEqual(PasswordStrength.score(""), 0)
        XCTAssertEqual(PasswordStrength.score("abcdefgh"), 1)
        XCTAssertEqual(PasswordStrength.score("Abcdefg1!"), 4)
    }
}
