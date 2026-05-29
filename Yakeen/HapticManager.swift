import UIKit
import CoreHaptics

@MainActor
final class HapticManager {
    static let shared = HapticManager()

    private var engine: CHHapticEngine?
    private var continuousPlayer: CHHapticPatternPlayer?

    private init() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            engine?.resetHandler = { [weak self] in
                guard let self else { return }
                Task { @MainActor in try? self.engine?.start() }
            }
            try engine?.start()
        } catch {}
    }

    // MARK: - Short feedback (unchanged callers)

    static func impact(style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }

    // MARK: - Sustained completion haptic (muted mode)

    func playLongCompletion() {
        guard let engine, CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            playFallbackLongCompletion()
            return
        }
        do {
            let events: [CHHapticEvent] = [
                CHHapticEvent(
                    eventType: .hapticContinuous,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)
                    ],
                    relativeTime: 0,
                    duration: 1.5
                )
            ]
            let pattern = try CHHapticPattern(events: events, parameters: [])
            continuousPlayer = try engine.makePlayer(with: pattern)
            try continuousPlayer?.start(atTime: CHHapticTimeImmediate)
        } catch {
            playFallbackLongCompletion()
        }
    }

    private func playFallbackLongCompletion() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.prepare()
        Task {
            for i in 0..<7 {
                if i > 0 { try? await Task.sleep(for: .seconds(0.12)) }
                generator.impactOccurred(intensity: 1.0)
            }
        }
    }
}
