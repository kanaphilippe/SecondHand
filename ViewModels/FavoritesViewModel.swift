import Foundation
import SwiftUI
import Combine      // ← Aggiungi Combine

class FavoritesViewModel: ObservableObject {
    @Published var favoriteItemIds: Set<String> = []
    private let favoritesKey = "user_favorites_"
    
    // INIT obbligatorio - può essere vuoto ma deve esistere
    init() {
        // Non carichiamo automaticamente perché serve userId
        // I favoriti verranno caricati quando l'utente fa login
        favoriteItemIds = []
    }
    
    func loadFavorites(for userId: String) {
        let key = favoritesKey + userId
        if let saved = UserDefaults.standard.array(forKey: key) as? [String] {
            favoriteItemIds = Set(saved)
        } else {
            favoriteItemIds = []
        }
    }
    
    func toggleFavorite(itemId: String, for userId: String) {
        if favoriteItemIds.contains(itemId) {
            favoriteItemIds.remove(itemId)
        } else {
            favoriteItemIds.insert(itemId)
        }
        saveFavorites(for: userId)
    }
    
    func isFavorite(itemId: String) -> Bool {
        favoriteItemIds.contains(itemId)
    }
    
    private func saveFavorites(for userId: String) {
        let key = favoritesKey + userId
        let array = Array(favoriteItemIds)
        UserDefaults.standard.set(array, forKey: key)
    }
}
