import SwiftUI

@main
struct SecondHandApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var itemsViewModel = ItemsViewModel()
    
    var body: some Scene {
        WindowGroup {
            if authViewModel.isLoggedIn {
                MainTabView()
                    .environmentObject(authViewModel)
                    .environmentObject(itemsViewModel)
            } else {
                LoginView()
                    .environmentObject(authViewModel)
            }
        }
    }
}
