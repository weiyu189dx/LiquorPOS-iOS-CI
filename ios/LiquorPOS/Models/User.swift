import Foundation

struct User: Identifiable, Codable {
    let id: Int
    let displayName: String
    let roles: [String]

    enum CodingKeys: String, CodingKey {
        case id, roles
        case displayName = "display_name"
    }
}
