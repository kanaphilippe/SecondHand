import Foundation
import SwiftUI
import Combine

class ItemsViewModel: ObservableObject {
    @Published var items: [Item] = []
    private let itemsFileName = "items.json"
    
    init() {
        loadItems()
    }
    
    private func getBundleItemsURL() -> URL? {
        return Bundle.main.url(forResource: "items", withExtension: "json")
    }
    
    private func getDocumentsItemsURL() -> URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0].appendingPathComponent(itemsFileName)
    }
    
    func loadItems() {
        let documentsURL = getDocumentsItemsURL()
        
        // Prova a caricare dai documenti (dove salviamo le modifiche)
        if FileManager.default.fileExists(atPath: documentsURL.path),
           let data = try? Data(contentsOf: documentsURL),
           let savedItems = try? JSONDecoder().decode([Item].self, from: data) {
            items = savedItems
            return
        }
        
        // Altrimenti carica dal bundle (file JSON iniziale)
        guard let bundleURL = getBundleItemsURL(),
              let data = try? Data(contentsOf: bundleURL),
              let initialItems = try? JSONDecoder().decode([Item].self, from: data) else {
            // Fallback: crea oggetti di esempio
            items = createSampleItems()
            saveItems()
            return
        }
        items = initialItems
    }
    
    // MARK: - Sample Items (con il nuovo modello address)
    private func createSampleItems() -> [Item] {
        return [
            Item(
                id: "item1",
                title: "iPhone 12",
                description: "Usato poco, perfettamente funzionante",
                cost: 450.0,
                condition: .excellent,
                payment: .satispay,
                address: "Piazza del Duomo, Milan, Italy",
                latitude: 45.4642,
                longitude: 9.1900,
                photoName: "default_item",
                sellerId: "vendor@example.com"
            ),
            Item(
                id: "item2",
                title: "Tavolo da giardino",
                description: "Piccoli graffi, robusto",
                cost: 35.0,
                condition: .damaged,
                payment: .cash,
                address: "Via Roma 10, Rome, Italy",
                latitude: 41.9028,
                longitude: 12.4964,
                photoName: "default_item",
                sellerId: "vendor@example.com"
            ),
            Item(
                id: "item3",
                title: "Libro di Swift",
                description: "Nuovo, mai aperto",
                cost: 25.0,
                condition: .new,
                payment: .debit,
                address: "Via Tornabuoni, Florence, Italy",
                latitude: 43.7696,
                longitude: 11.2558,
                photoName: "default_item",
                sellerId: "customer@example.com"
            )
        ]
    }
    
    func saveItems() {
        let documentsURL = getDocumentsItemsURL()
        let data = try? JSONEncoder().encode(items)
        try? data?.write(to: documentsURL)
    }
    
    func addItem(_ item: Item) {
        items.append(item)
        saveItems()
    }
    
    func deleteItem(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        saveItems()
    }
    
    func deleteItem(_ item: Item) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items.remove(at: index)
            saveItems()
        }
    }
    
    func updateItem(_ item: Item) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index] = item
            saveItems()
        }
    }
    
    func getItemsBySeller(sellerId: String) -> [Item] {
        items.filter { $0.sellerId == sellerId }
    }
}
