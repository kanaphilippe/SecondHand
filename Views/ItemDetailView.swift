import SwiftUI
import MapKit

struct ItemDetailView: View {
    let item: Item
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var favoritesViewModel: FavoritesViewModel
    @State private var region: MKCoordinateRegion
    
    init(item: Item) {
        self.item = item
        _region = State(initialValue: MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: item.latitude, longitude: item.longitude),
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        ))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Photo
                Group {
                    if UIImage(named: item.photoName) != nil {
                        Image(item.photoName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "photo.fill")
                            .resizable()
                            .scaledToFit()
                            .padding(60)
                            .foregroundColor(.gray)
                    }
                }
                .frame(height: 300)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.1))
                .clipped()
                
                VStack(alignment: .leading, spacing: 12) {
                    // Title and price
                    HStack {
                        Text(item.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        Text("€\(item.cost, specifier: "%.2f")")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                    }
                    
                    // Condition
                    HStack {
                        Text("Condition:")
                            .fontWeight(.semibold)
                        Text(item.condition.rawValue)
                    }
                    .font(.subheadline)
                    
                    // Payment
                    HStack {
                        Text("Payment:")
                            .fontWeight(.semibold)
                        Text(item.payment.rawValue)
                    }
                    .font(.subheadline)
                    
                    Divider()
                    
                    // Description
                    Text("Description")
                        .font(.headline)
                    Text(item.description)
                        .font(.body)
                        .foregroundColor(.gray)
                    
                    Divider()
                    
                    // Location section (UPDATED: shows address instead of raw coordinates)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Location")
                            .font(.headline)
                        
                        Text(item.address)   // Full address string
                            .font(.subheadline)
                            .foregroundColor(.blue)
                            .padding(.bottom, 4)
                        
                        // Map
                        Map(coordinateRegion: $region, annotationItems: [item]) { item in
                            MapMarker(coordinate: CLLocationCoordinate2D(latitude: item.latitude, longitude: item.longitude), tint: .red)
                        }
                        .frame(height: 200)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if shouldShowFavoriteButton() {
                    Button(action: toggleFavorite) {
                        Image(systemName: favoritesViewModel.isFavorite(itemId: item.id) ? "heart.fill" : "heart")
                            .foregroundColor(.red)
                    }
                }
            }
        }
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

#Preview {
    let sampleItem = Item(
        id: "1",
        title: "iPhone 12",
        description: "Great condition",
        cost: 450,
        condition: .excellent,
        payment: .satispay,
        address: "Piazza del Duomo, Milan, Italy",   // address now required
        latitude: 45.4642,
        longitude: 9.1900,
        photoName: "iphone12",
        sellerId: "vendor@example.com"
    )
    return ItemDetailView(item: sampleItem)
        .environmentObject(AuthViewModel())
        .environmentObject(FavoritesViewModel())
}
