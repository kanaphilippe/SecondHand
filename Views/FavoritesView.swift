import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var itemsViewModel: ItemsViewModel
    @EnvironmentObject var favoritesViewModel: FavoritesViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var favoriteItems: [Item] {
        itemsViewModel.items.filter { item in
            favoritesViewModel.isFavorite(itemId: item.id)
        }
    }
    
    var body: some View {
        NavigationView {
            Group {
                if favoriteItems.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "heart.slash")
                            .font(.system(size: 70))
                            .foregroundColor(.gray)
                        Text("No favorites yet")
                            .font(.title2)
                            .foregroundColor(.gray)
                        Text("Tap the heart icon on items you like")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(favoriteItems) { item in
                                NavigationLink(destination: ItemDetailView(item: item)) {
                                    ItemRowView(item: item)
                                        .padding(.horizontal)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Favorites")
            .refreshable {
                itemsViewModel.loadItems()
                if let userId = authViewModel.currentUser?.id {
                    favoritesViewModel.loadFavorites(for: userId)
                }
            }
        }
    }
}

#Preview {
    FavoritesView()
        .environmentObject(ItemsViewModel())
        .environmentObject(FavoritesViewModel())
        .environmentObject(AuthViewModel())
}
