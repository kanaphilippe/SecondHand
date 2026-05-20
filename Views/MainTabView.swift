import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var itemsViewModel: ItemsViewModel
    @StateObject private var favoritesViewModel = FavoritesViewModel()
    
    var body: some View {
        let effectiveRole = authViewModel.currentEffectiveRole
        
        TabView {
            // Home Tab (all items)
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            // Favorites Tab (visible to customers + vendors in customer mode)
            if effectiveRole == .customer || authViewModel.currentUser?.role == .customer {
                FavoritesView()
                    .tabItem {
                        Label("Favorites", systemImage: "heart.fill")
                    }
            }
            
            // Add Item Tab (visible only to vendors and admins based on effective role)
            if effectiveRole == .vendor || effectiveRole == .admin {
                AddItemView()
                    .tabItem {
                        Label("Sell", systemImage: "plus.circle.fill")
                    }
            }
            
            // Admin Panel Tab (only visible to admin users, regardless of effective role)
            if authViewModel.currentUser?.role == .admin {
                AdminPanelView()
                    .tabItem {
                        Label("Admin", systemImage: "shield.fill")
                    }
            }
            
            // Profile Tab (always visible)
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
        .environmentObject(favoritesViewModel)
        .onAppear {
            if let userId = authViewModel.currentUser?.id {
                favoritesViewModel.loadFavorites(for: userId)
            }
        }
        .onChange(of: authViewModel.currentUser?.id) { newUserId in
            if let userId = newUserId {
                favoritesViewModel.loadFavorites(for: userId)
            }
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthViewModel())
        .environmentObject(ItemsViewModel())
}
