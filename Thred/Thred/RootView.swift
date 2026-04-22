import SwiftUI
import ThredDesign

struct RootView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem {
                    Label("Today", systemImage: "circle.grid.2x2")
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
struct TrendsView: View {
    var body: some View {
        NavigationStack {
            PlaceholderSurface(
                title: "Trends",
                message: "Your symptom trends over time. Arriving in Phase 3C with Swift Charts."
            )
            .navigationTitle("Trends")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct NetworkView: View {
    var body: some View {
        NavigationStack {
            PlaceholderSurface(
                title: "Network",
                message: "Your personal symptom network, estimated after 14 days of check-ins."
            )
            .navigationTitle("Network")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct PlaceholderSurface: View {
    let title: String
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.md) {
            Text(title.uppercased())
                .thredCaptionChrome()
            Text(message)
                .font(.thredBodyLarge())
                .foregroundStyle(Color.thredPrimaryText)
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.Spacing.lg)
        .background(Color.thredBackground)
    }
}

#Preview {
    RootView()
}
