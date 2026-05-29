import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            SetupView()
                .tabItem {
                    Label("Counter", systemImage: "circle.dotted.circle")
                }
                .accessibilityLabel(String(localized: "Counter tab"))

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "list.bullet.rectangle")
                }
                .accessibilityLabel(String(localized: "History tab"))

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .accessibilityLabel(String(localized: "Settings tab"))
        }
    }
}
