import Foundation

struct User: Codable, Identifiable, Equatable {
    let id: UUID
    var name: String
    var email: String

    var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? name
    }
}
