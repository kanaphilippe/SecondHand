import Foundation
import CoreLocation

class GeocodingService {
    private let geocoder = CLGeocoder()
    
    /// Convert address string to coordinates (latitude, longitude)
    func geocodeAddress(_ address: String, completion: @escaping (Result<(latitude: Double, longitude: Double), Error>) -> Void) {
        geocoder.geocodeAddressString(address) { placemarks, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let placemark = placemarks?.first,
                  let location = placemark.location else {
                completion(.failure(NSError(domain: "Geocoding", code: 404, userInfo: [NSLocalizedDescriptionKey: "Address not found"])))
                return
            }
            
            completion(.success((latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)))
        }
    }
}
