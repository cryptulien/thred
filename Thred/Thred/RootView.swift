import SwiftUI
import ThredDesign

struct RootView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem {
                    Label("Today", systemImage: "circle.grid.2x2")
                }
            JournalView()
                .tabItem {
                    Label("Journal", systemImage: "book.closed")
                }
            TrendsView()
                .tabItem {
                    Label("Trends", systemImage: "chart.line.uptrend.xyaxis")
                }
            NetworkView()
                .tabItem {
                    Label("Network", systemImage: "circle.hexagongrid.circle")
                }
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
        .tint(.thredIndigo)
    }
}

// Stubs for phases 3B / 3C.

#Preview {
    RootView()
}
