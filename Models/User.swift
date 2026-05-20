import Foundation

enum UserRole: String, Codable {
    case admin = "admin"
    case vendor = "vendor"
    case customer = "customer"
}

struct User: Identifiable, Codable {
    let id: String
    let email: String
    var passwordHash: String
    let role: UserRole
}
