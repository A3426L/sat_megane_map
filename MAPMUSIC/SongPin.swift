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
extension SongPin {
    static func makeURL(from text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        
        let fixed = trimmed.contains("://") ? trimmed : "https://\(trimmed)"
        
        guard let url = URL(string: fixed),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              url.host != nil else { return nil }
        return url
    }
    
    var songLink: URL? {
        SongPin.makeURL(from: songURL)
    }
}
