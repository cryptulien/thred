import XCTest
@testable import ThredFixtures
@testable import ThredEngine
import ThredPersistence

final class DemoSeedTests: XCTestCase {

    func test_regenerateFixture_writable() throws {
        guard ProcessInfo.processInfo.environment["THRED_REGENERATE_FIXTURES"] == "1" else {
            throw XCTSkip("set THRED_REGENERATE_FIXTURES=1 to regenerate")
        }
        let repoRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // ThredFixturesTests/
            .deletingLastPathComponent() // Tests/
            .deletingLastPathComponent() // repo root
        let target = repoRoot
            .appendingPathComponent("Sources/ThredFixtures/Resources/demo-seed-14d.json")
        try FileManager.default.createDirectory(
            at: target.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try DemoSeed.regenerate(to: target)
        let data = try Data(contentsOf: target)
        XCTAssertGreaterThan(data.count, 100)
    }

    static let demoWindow = 28 // days; 1 check-in per day at 20:00

    func test_seedHasOneCheckInPerDayOverWindow() throws {
        let checkIns = try DemoSeed.load()
        XCTAssertEqual(checkIns.count, Self.demoWindow)
        let calendar = Calendar(identifier: .gregorian)
        let days = Set(checkIns.map { calendar.startOfDay(for: $0.timestamp) })
        XCTAssertEqual(days.count, Self.demoWindow)
    }

    /// Builds a `demoWindow`-row × n-symptom matrix used by the MVP demo flow
    /// (1 check-in per day at 20:00).
    private func demoMatrix(_ checkIns: [CheckIn], symptoms: [SymptomCode]) -> [[Double]] {
        let ordered = checkIns.sorted { $0.timestamp < $1.timestamp }
        return ordered.map { check in
            symptoms.map { sym in check.scores[sym] ?? 5.0 }
        }
    }

    func test_seedProducesMoodHubInNetwork() throws {
        let checkIns = try DemoSeed.load()
        let symptoms: [SymptomCode] = [.mood, .sleep, .rumination, .anxiety, .energy, .social]
        let x = demoMatrix(checkIns, symptoms: symptoms)
        XCTAssertEqual(x.count, Self.demoWindow)
        let result = MLVar.estimate(x)
        let strength = Centrality.strength(result.contemporaneous)
        let hub = strength.indices.max(by: { strength[$0] < strength[$1] })!
        XCTAssertEqual(symptoms[hub], .mood, "seeded narrative must produce mood hub; strengths: \(strength)")
    }

    func test_seedShowsSleepToMoodLagCoupling() throws {
        let checkIns = try DemoSeed.load()
        let symptoms: [SymptomCode] = [.mood, .sleep, .rumination, .anxiety, .energy, .social]
        let x = demoMatrix(checkIns, symptoms: symptoms)
        let result = MLVar.estimate(x)
        let moodIdx = symptoms.firstIndex(of: .mood)!
        let sleepIdx = symptoms.firstIndex(of: .sleep)!
        XCTAssertGreaterThan(
            result.temporal[moodIdx][sleepIdx], 0.0,
            "sleep_{t-1} → mood_t must be positive in the seeded narrative; got \(result.temporal[moodIdx][sleepIdx])"
        )
    }
}
