import SwiftUI
import SwiftData

@main
struct YakeenApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: DhikrEntry.self)
        }
    }
}
