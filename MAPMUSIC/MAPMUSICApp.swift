import SwiftUI
import SwiftData

@main
struct MAPMUSICApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: SongPin.self)
    }
}
