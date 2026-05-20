import Foundation

enum Condition: String, CaseIterable, Codable {
    case new = "Nuovo"
    case excellent = "Ottimo"
    case damaged = "Danneggiato"
}

enum PaymentType: String, CaseIterable, Codable {
    case cash = "Contanti"
    case debit = "Bancomat"
    case satispay = "Satispay"
}

struct Item: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let cost: Double
    let condition: Condition
    let payment: PaymentType
    let address: String          // NEW: full address string (e.g., "Via Mazzini 61, Alessandria, Italy")
    let latitude: Double         // keep for map display
    let longitude: Double        // keep for map display
    let photoName: String
    let sellerId: String
    
    enum CodingKeys: String, CodingKey {
        case id, title, description, cost, condition, payment
        case address, latitude, longitude, photoName, sellerId
    }
}
