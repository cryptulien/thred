import SwiftUI
import SwiftData
import ThredDesign

@main
struct ThredApp: App {

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false

    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedOnboarding {
                    RootView()
                } else {
                    OnboardingView {
                        hasCompletedOnboarding = true
                    }
                }
            }
            .tint(.thredIndigo)
            .background(Color.thredBackground.ignoresSafeArea())
        }
        .modelContainer(for: [
            CheckInEntity.self,
            NetworkSnapshotEntity.self,
            ShareEventEntity.self,
        ])
    }
}
