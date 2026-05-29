import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            SetupView()
                .tabItem {
                    Label("Counter", systemImage: "circle.dotted.circle")
                }
                .accessibilityLabel("Counter tab")

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "list.bullet.rectangle")
                }
                .accessibilityLabel("History tab")
        }
    }
}
