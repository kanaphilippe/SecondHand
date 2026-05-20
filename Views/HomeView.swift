import SwiftUI

struct HomeView: View {
    @EnvironmentObject var itemsViewModel: ItemsViewModel
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var favoritesViewModel: FavoritesViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(itemsViewModel.items) { item in
                        NavigationLink(destination: ItemDetailView(item: item)) {
                            ItemRowView(item: item)
                                .padding(.horizontal)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Items for Sale")
            .refreshable {
                itemsViewModel.loadItems()
            }
        }
    }
}

// MARK: - Item Row View (SUB-VIEW - DEFINITA QUI SOTTO)
struct ItemRowView: View {
    let item: Item
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var favoritesViewModel: FavoritesViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            // Photo
            if UIImage(named: item.photoName) != nil {
                Image(item.photoName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                Image(systemName: "photo.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.gray)
                    .background(Color.gray.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.headline)
                
                Text(item.description)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                HStack {
                    Text("€\(item.cost, specifier: "%.2f")")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    
                    Spacer()
                    
                    Text(item.condition.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.yellow.opacity(0.3))
                        .cornerRadius(5)
                }
            }
            
            Spacer()
            
            // Favorite button
            if shouldShowFavoriteButton() {
                Button(action: toggleFavorite) {
                    Image(systemName: favoritesViewModel.isFavorite(itemId: item.id) ? "heart.fill" : "heart")
                        .foregroundColor(.red)
                        .font(.title2)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private func shouldShowFavoriteButton() -> Bool {
        let effectiveRole = authViewModel.currentEffectiveRole
        return effectiveRole == .customer || authViewModel.currentUser?.role == .customer
    }
    
    private func toggleFavorite() {
        guard let userId = authViewModel.currentUser?.id else { return }
        favoritesViewModel.toggleFavorite(itemId: item.id, for: userId)
    }
}

// MARK: - Preview
#Preview {
    HomeView()
        .environmentObject(ItemsViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(FavoritesViewModel())
}
