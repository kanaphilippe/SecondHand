import Foundation
import SwiftUI
import Combine      // ← FONDAMENTALE per ObservableObject e @Published

class AuthViewModel: ObservableObject {
    @Published var currentUser: User?
    @Published var currentEffectiveRole: UserRole = .customer
    @Published var isLoggedIn = false
    
    private var users: [User] = []
    private let usersFileName = "users.json"
    
    // Aggiungi questo init esplicito
    init() {
        loadUsers()
        if users.isEmpty {
            createDefaultUsers()
            saveUsers()
        }
        
        // Ripristina sessione se esistente
        if let savedUserData = UserDefaults.standard.data(forKey: "currentUser"),
           let savedUser = try? JSONDecoder().decode(User.self, from: savedUserData) {
            currentUser = savedUser
            currentEffectiveRole = savedUser.role
            isLoggedIn = true
        }
    }
    
    // MARK: - Load/Save from documents directory
    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private func loadUsers() {
        let fileURL = getDocumentsDirectory().appendingPathComponent(usersFileName)
        guard let data = try? Data(contentsOf: fileURL) else { return }
        users = (try? JSONDecoder().decode([User].self, from: data)) ?? []
    }
    
    private func saveUsers() {
        let fileURL = getDocumentsDirectory().appendingPathComponent(usersFileName)
        let data = try? JSONEncoder().encode(users)
        try? data?.write(to: fileURL)
    }
    
    private func createDefaultUsers() {
        users = [
            User(id: UUID().uuidString, email: "admin@example.com", passwordHash: "admin", role: .admin),
            User(id: UUID().uuidString, email: "vendor@example.com", passwordHash: "1234", role: .vendor),
            User(id: UUID().uuidString, email: "customer@example.com", passwordHash: "1234", role: .customer)
        ]
    }
    
    // MARK: - Authentication
    func login(email: String, password: String) -> Bool {
        if let user = users.first(where: { $0.email == email && $0.passwordHash == password }) {
            currentUser = user
            currentEffectiveRole = user.role
            isLoggedIn = true
            
            if let encoded = try? JSONEncoder().encode(user) {
                UserDefaults.standard.set(encoded, forKey: "currentUser")
            }
            return true
        }
        return false
    }
    
    func logout() {
        currentUser = nil
        currentEffectiveRole = .customer
        isLoggedIn = false
        UserDefaults.standard.removeObject(forKey: "currentUser")
    }
    
    func register(email: String, password: String, role: UserRole) -> Bool {
        if users.contains(where: { $0.email == email }) {
            return false
        }
        
        let newUser = User(
            id: UUID().uuidString,
            email: email,
            passwordHash: password,
            role: role
        )
        users.append(newUser)
        saveUsers()
        return login(email: email, password: password)
    }
    
    func switchRoleForVendor(to role: UserRole) {
        guard currentUser?.role == .vendor else { return }
        if role == .customer || role == .vendor {
            currentEffectiveRole = role
        }
    }
    
    func resetToOriginalRole() {
        if let user = currentUser {
            currentEffectiveRole = user.role
        }
    }
}
