import Foundation
import ThredPersistence

public enum DemoSeed {

    public enum Failure: Error, Equatable { case seedMissing }

    /// Returns the deterministic, hand-crafted 14-day demo fixture.
    public static func load() throws -> [CheckIn] {
        try load(bundle: .module)
    }

    public static func load(bundle: Bundle) throws -> [CheckIn] {
        guard let url = bundle.url(forResource: "demo-seed-14d", withExtension: "json", subdirectory: "Resources")
            ?? bundle.url(forResource: "demo-seed-14d", withExtension: "json") else {
            throw Failure.seedMissing
        }
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([CheckIn].self, from: data)
    }

    /// Regenerates the JSON on disk. Not called at runtime — this is the authoring
    /// helper invoked once (via THRED_REGENERATE_FIXTURES=1 in tests) to produce the
    /// committed fixture. Seeded RNG gives byte-stable output across machines.
    public static func regenerate(to url: URL) throws {
        let checkIns = synthesise()
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(checkIns)
        try data.write(to: url)
    }

    /// Number of days covered by the seed. 28 days = 4 weeks of daily check-ins,
    /// which is the standard EMA study length in the literature and gives mlVAR
    /// enough observations for a stable contemporaneous network with 6 nodes.
    public static let windowDays = 28

    static func synthesise() -> [CheckIn] {
        var rng = SeededRandom(seed: 20260422)
        // One daily check-in at 20:00 local, `windowDays` total — matches MVP cadence.
        let start = ISO8601DateFormatter().date(from: "2026-03-25T20:00:00Z")!
        var out: [CheckIn] = []

        // Narrative across 4 weeks:
        //   Week 1 — settling in, mood stable (7).
        //   Week 2 — sleep deteriorates mid-week, mood follows with one-day lag.
        //   Week 3 — pitch on D18, journal entry the evening, sleep begins to recover.
        //   Week 4 — mood rebuilds as sleep restores.
        // Mood is the common upstream for every downstream variable, so the
        // contemporaneous network puts mood at the centre.
        for day in 0..<Self.windowDays {
            let sleepToday = sleepCurve(day)
            let sleepYesterday = sleepCurve(day - 1)
            let moodBase = clamp(4.0 + 0.9 * (sleepYesterday - 5.0) + rng.gauss() * 0.25)
            // All downstream variables depend on mood directly with independent noise.
            let anxietyBase = clamp(6.5 - 0.65 * moodBase + rng.gauss() * 0.3)
            let ruminationBase = clamp(6.0 - 0.55 * moodBase + rng.gauss() * 0.3)
            let energyBase = clamp(1.5 + 0.7 * moodBase + rng.gauss() * 0.3)
            let socialBase = clamp(0.8 + 0.8 * moodBase + rng.gauss() * 0.3)
            let concentrationBase = clamp(1.5 + 0.65 * moodBase + rng.gauss() * 0.3)
            let selfWorthBase = clamp(1.0 + 0.75 * moodBase + rng.gauss() * 0.3)

            let ts = start.addingTimeInterval(Double(day) * 86_400)
            let scores: [SymptomCode: Double] = [
                .mood: clamp(moodBase + rng.gauss() * 0.12),
                .sleep: clamp(sleepToday + rng.gauss() * 0.12),
                .rumination: clamp(ruminationBase + rng.gauss() * 0.12),
                .anxiety: clamp(anxietyBase + rng.gauss() * 0.12),
                .energy: clamp(energyBase + rng.gauss() * 0.12),
                .social: clamp(socialBase + rng.gauss() * 0.12),
                .concentration: clamp(concentrationBase + rng.gauss() * 0.12),
                .phq9q9: clamp(selfWorthBase + rng.gauss() * 0.12),
            ]
            let lifeEvent: LifeEventTag? = {
                switch day {
                case 10: return .work
                case 18: return .work
                default: return nil
                }
            }()
            let journal: String? = day == 18
                ? "Finished the pitch tonight. Big relief. Went to bed earlier than usual."
                : nil
            out.append(CheckIn(
                id: UUID(uuidString: seededUUID(day: day))!,
                timestamp: ts,
                scores: scores,
                lifeEvent: lifeEvent,
                journal: journal
            ))
        }
        return out
    }

    private static func sleepCurve(_ day: Int) -> Double {
        // 28-day arc: baseline → gradual deterioration → crash → pitch recovery → rebuild.
        //              W1 stable       W2 decline     W3 crash+pitch   W4 recovery
        let series: [Double] = [
            7.0, 7.0, 7.0, 6.8, 6.8, 6.6, 6.5,         // W1 (D0-6)  stable
            6.3, 6.0, 5.7, 5.3, 5.0, 4.6, 4.4,         // W2 (D7-13) decline
            4.2, 4.0, 4.0, 4.1, 5.0, 5.8, 6.2,         // W3 (D14-20) crash, pitch D18, recovery begins
            6.5, 6.7, 6.8, 6.9, 7.0, 7.0, 7.0,         // W4 (D21-27) rebuild
        ]
        let d = max(0, min(series.count - 1, day))
        return series[d]
    }

    private static func clamp(_ v: Double) -> Double { max(0, min(10, v)) }

    /// Deterministic UUID per day so regenerate() produces byte-stable output.
    private static func seededUUID(day: Int) -> String {
        String(format: "00000000-0000-4000-8000-%012d", day * 100 + 1)
    }
}

/// Deterministic RNG (SplitMix64) so regenerate() produces byte-stable JSON.
struct SeededRandom {
    var state: UInt64
    init(seed: UInt64) { self.state = seed &* 0x9E3779B97F4A7C15 | 1 }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z &>> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z &>> 27)) &* 0x94D049BB133111EB
        z = z ^ (z &>> 31)
        return z
    }
    mutating func uniform() -> Double { Double(next() >> 11) / Double(1 << 53) }
    mutating func gauss() -> Double {
        let u1 = max(1e-12, uniform())
        let u2 = uniform()
        return (-2 * log(u1)).squareRoot() * cos(2 * .pi * u2)
    }
}
