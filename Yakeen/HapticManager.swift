import UIKit

struct HapticManager {
    @MainActor
    static func impact() {
        let g = UIImpactFeedbackGenerator(style: .light)
        g.impactOccurred()
    }

    @MainActor
    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let g = UINotificationFeedbackGenerator()
        g.notificationOccurred(type)
    }
}
