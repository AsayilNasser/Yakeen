import Foundation
import SwiftData

@Model
final class DhikrEntry {
    var name: String
    var count: Int
    var date: Date

    init(name: String, count: Int, date: Date = .now) {
        self.name = name
        self.count = count
        self.date = date
    }
}
