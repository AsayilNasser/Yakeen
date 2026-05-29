import SwiftUI

struct SettingsView: View {
    @AppStorage("audioMuted") private var isMuted = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(isOn: $isMuted) {
                        Label(
                            String(localized: "Mute Audio Effects"),
                            systemImage: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill"
                        )
                    }
                    .accessibilityLabel(String(localized: "Mute Audio Effects"))
                    .accessibilityHint(
                        isMuted
                            ? String(localized: "Audio effects are muted. Toggle to unmute.")
                            : String(localized: "Audio effects are active. Toggle to mute.")
                    )
                } header: {
                    Text("Audio")
                }
            }
            .navigationTitle("Settings")
        }
    }
}
