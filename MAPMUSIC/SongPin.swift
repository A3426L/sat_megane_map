import SwiftData
import CoreLocation

@Model
final class SongPin {
    var title: String
    var artist: String
    var songURL: String
    var latitude: Double
    var longitude: Double
    var createdAt: Date

    // 保存対象外(computed property は SwiftData が無視する)
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    init(title: String, artist: String, songURL: String, coordinate: CLLocationCoordinate2D) {
        self.title = title
        self.artist = artist
        self.songURL = songURL
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
        self.createdAt = .now
    }
}
