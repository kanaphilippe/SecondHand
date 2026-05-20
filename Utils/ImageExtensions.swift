import SwiftUI

extension Image {
    init(itemPhotoName: String) {
        if UIImage(named: itemPhotoName) != nil {
            self.init(itemPhotoName)
        } else {
            self.init(systemName: "photo.fill")
        }
    }
}
