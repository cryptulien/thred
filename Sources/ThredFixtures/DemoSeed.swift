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

    static func synthesise() -> [CheckIn] {
        var rng = SeededRandom(seed: 20260422)
        let start = ISO8601DateFormatter().date(from: "2026-04-08T08:00:00Z")!
        let anchors: [TimeInterval] = [0, 6 * 3600, 12 * 3600]
        var out: [CheckIn] = []

        // Narrative: sleep deteriorates D0..D5 from 7 → 4 then recovers after a
        // mid-week pitch at D7. Mood tracks sleep with a one-day lag and then becomes
        // the common upstream for every downstream variable — this is what makes mood
        // the hub in the contemporaneous network.
        for day in 0..<14 {
            let sleepToday = sleepCurve(day)
            let sleepYesterday = sleepCurve(day - 1)
            let moodBase = clamp(4.0 + 0.9 * (sleepYesterday - 5.0) + rng.gauss() * 0.25)
            // All four downstream variables depend on mood directly with independent noise.
            // This produces a mood-centred contemporaneous network.
            let anxietyBase = clamp(6.5 - 0.65 * moodBase + rng.gauss() * 0.3)
            let ruminationBase = clamp(6.0 - 0.55 * moodBase + rng.gauss() * 0.3)
            let energyBase = clamp(1.5 + 0.7 * moodBase + rng.gauss() * 0.3)
            let socialBase = clamp(0.8 + 0.8 * moodBase + rng.gauss() * 0.3)

            for a in anchors {
                let ts = start.addingTimeInterval(Double(day) * 86_400 + a)
                let scores: [SymptomCode: Double] = [
                    .mood: clamp(moodBase + rng.gauss() * 0.2),
                    .sleep: clamp(sleepToday + rng.gauss() * 0.15),
                    .rumination: clamp(ruminationBase + rng.gauss() * 0.2),
                    .anxiety: clamp(anxietyBase + rng.gauss() * 0.2),
                    .energy: clamp(energyBase + rng.gauss() * 0.2),
                    .social: clamp(socialBase + rng.gauss() * 0.2),
                ]
                out.append(CheckIn(
                    id: UUID(uuidString: seededUUID(day: day, anchor: a))!,
                    timestamp: ts,
                    scores: scores,
                    lifeEvent: (day == 3 || day == 7) ? .work : nil,
                    journal: day == 7 && a == anchors.last ? "Finished the pitch deck tonight. Big relief." : nil
                ))
            }
        }
        return out
    }

    private static func sleepCurve(_ day: Int) -> Double {
        let series: [Double] = [7, 6.5, 6, 5, 4.5, 4, 4.5, 6, 6.5, 7, 7, 7, 6.5, 6.5]
        let d = max(0, min(series.count - 1, day))
        return series[d]
    }

    private static func clamp(_ v: Double) -> Double { max(0, min(10, v)) }

    /// Deterministic UUID per (day, anchor) so regenerate() produces byte-stable output.
    private static func seededUUID(day: Int, anchor: TimeInterval) -> String {
        let anchorBucket: Int
        switch anchor {
        case 0: anchorBucket = 1
        case 6 * 3600: anchorBucket = 2
        default: anchorBucket = 3
        }
        return String(
            format: "00000000-0000-4000-8000-%012d",
            day * 100 + anchorBucket
        )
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
