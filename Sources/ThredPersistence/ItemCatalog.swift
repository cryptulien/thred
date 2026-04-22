import Foundation

/// The clinical-item catalogue. Source of truth for everything the patient is asked.
/// Values here must match `docs/clinical-items.md`. If they drift, the tests fail.
public struct ClinicalItem: Sendable, Equatable, Hashable, Identifiable {
    public let code: SymptomCode
    /// Short label used in chips, trends, and the summary strip. ≤ 20 chars.
    public let label: String
    /// The sentence the patient reads above the slider.
    public let promptText: String
    /// What slider value 0 means, in the patient's language.
    public let lowAnchor: String
    /// What slider value 10 means, in the patient's language.
    public let highAnchor: String
    /// Whether a higher slider value means a worse clinical state.
    public let direction: SymptomDirection
    /// Scale family the item came from.
    public let scaleFamily: ScaleFamily
    /// Cluster tag used by the adaptive-item selector to keep coverage balanced.
    public let cluster: Cluster
    /// One-line source citation, e.g. "PHQ-9 #1, rephrased for EMA".
    public let source: String

    public var id: SymptomCode { code }

    public enum Cluster: String, Sendable, Hashable, CaseIterable {
        case coreAffect       = "core_affect"
        case anxietyCluster   = "anxiety_cluster"
        case sleep
        case cognitive
        case somatic
        case interpersonal
    }
}

public enum ItemCatalog {

    /// The canonical catalogue — 16 items drawn from PHQ-9, GAD-7, and published EMA research.
    /// Order reflects cluster grouping and is stable — relied upon by tests and by the
    /// deterministic fallback rotation in the adaptive selector.
    public static let all: [ClinicalItem] = [
        // MARK: Core affect
        .init(
            code: .mood,
            label: "Mood",
            promptText: "Overall mood since your last check-in",
            lowAnchor: "very low",
            highAnchor: "very good",
            direction: .higherIsBetter,
            scaleFamily: .custom,
            cluster: .coreAffect,
            source: "custom / aligns with Wichers 2015"
        ),
        .init(
            code: .anhedonia,
            label: "Anhedonia",
            promptText: "Interest or pleasure in your usual activities",
            lowAnchor: "absent",
            highAnchor: "as usual",
            direction: .higherIsBetter,
            scaleFamily: .phq9,
            cluster: .coreAffect,
            source: "PHQ-9 #1, rephrased for EMA"
        ),
        .init(
            code: .phq9q2,
            label: "Down",
            promptText: "Feeling down, depressed, or hopeless",
            lowAnchor: "not at all",
            highAnchor: "nearly all day",
            direction: .higherIsWorse,
            scaleFamily: .phq9,
            cluster: .coreAffect,
            source: "PHQ-9 #2 verbatim"
        ),

        // MARK: Anxiety cluster
        .init(
            code: .anxiety,
            label: "Anxiety",
            promptText: "Feeling nervous or on edge",
            lowAnchor: "not at all",
            highAnchor: "nearly all day",
            direction: .higherIsWorse,
            scaleFamily: .gad7,
            cluster: .anxietyCluster,
            source: "GAD-7 #1"
        ),
        .init(
            code: .worry,
            label: "Worry",
            promptText: "Unable to stop or control worrying",
            lowAnchor: "not at all",
            highAnchor: "nearly all day",
            direction: .higherIsWorse,
            scaleFamily: .gad7,
            cluster: .anxietyCluster,
            source: "GAD-7 #2"
        ),
        .init(
            code: .gad7q5,
            label: "Restless",
            promptText: "Restless, hard to sit still",
            lowAnchor: "not at all",
            highAnchor: "nearly all day",
            direction: .higherIsWorse,
            scaleFamily: .gad7,
            cluster: .anxietyCluster,
            source: "GAD-7 #5"
        ),

        // MARK: Sleep
        .init(
            code: .sleep,
            label: "Sleep quality",
            promptText: "Quality of last night's sleep",
            lowAnchor: "poor",
            highAnchor: "restorative",
            direction: .higherIsBetter,
            scaleFamily: .custom,
            cluster: .sleep,
            source: "custom / Pittsburgh-inspired"
        ),

        // MARK: Cognitive
        .init(
            code: .rumination,
            label: "Rumination",
            promptText: "How much you've been stuck on negative thoughts",
            lowAnchor: "not at all",
            highAnchor: "constantly",
            direction: .higherIsWorse,
            scaleFamily: .custom,
            cluster: .cognitive,
            source: "Nolen-Hoeksema 1991, rephrased"
        ),
        .init(
            code: .concentration,
            label: "Concentration",
            promptText: "How able you felt to concentrate",
            lowAnchor: "not at all",
            highAnchor: "fully",
            direction: .higherIsBetter,
            scaleFamily: .phq9,
            cluster: .cognitive,
            source: "PHQ-9 #7, inverted"
        ),

        // MARK: Somatic / energy
        .init(
            code: .energy,
            label: "Energy",
            promptText: "Your physical energy",
            lowAnchor: "exhausted",
            highAnchor: "vigorous",
            direction: .higherIsBetter,
            scaleFamily: .phq9,
            cluster: .somatic,
            source: "PHQ-9 #4, inverted"
        ),
        .init(
            code: .somaticTension,
            label: "Tension",
            promptText: "Muscle tension or physical restlessness",
            lowAnchor: "none",
            highAnchor: "severe",
            direction: .higherIsWorse,
            scaleFamily: .gad7,
            cluster: .somatic,
            source: "GAD-7 somatic facet"
        ),
        .init(
            code: .appetite,
            label: "Appetite",
            promptText: "Your appetite",
            lowAnchor: "absent",
            highAnchor: "as usual",
            direction: .higherIsBetter,
            scaleFamily: .phq9,
            cluster: .somatic,
            source: "PHQ-9 #5 (unipolar signal for MVP)"
        ),

        // MARK: Interpersonal / meaning
        .init(
            code: .social,
            label: "Social",
            promptText: "How connected you felt to the people in your life",
            lowAnchor: "isolated",
            highAnchor: "connected",
            direction: .higherIsBetter,
            scaleFamily: .custom,
            cluster: .interpersonal,
            source: "Myin-Germeys, social domain"
        ),
        .init(
            code: .phq9q9,
            label: "Self-worth",
            promptText: "Your sense of self-worth",
            lowAnchor: "feeling like a failure",
            highAnchor: "feeling capable",
            direction: .higherIsBetter,
            scaleFamily: .phq9,
            cluster: .interpersonal,
            source: "PHQ-9 #6, rephrased positively"
        ),
        .init(
            code: .irritability,
            label: "Irritability",
            promptText: "How easily you were annoyed or angered",
            lowAnchor: "not at all",
            highAnchor: "nearly all day",
            direction: .higherIsWorse,
            scaleFamily: .custom,
            cluster: .interpersonal,
            source: "ICD-11 mood facet"
        ),
        .init(
            code: .gad7q3,
            label: "Worry spreading",
            promptText: "Worrying too much about different things",
            lowAnchor: "not at all",
            highAnchor: "nearly all day",
            direction: .higherIsWorse,
            scaleFamily: .gad7,
            cluster: .anxietyCluster,
            source: "GAD-7 #3"
        ),
    ]

    /// O(1) lookup by code. Returns nil if the symptom is not in the catalogue.
    public static func item(for code: SymptomCode) -> ClinicalItem? {
        index[code]
    }

    public static let index: [SymptomCode: ClinicalItem] = Dictionary(
        uniqueKeysWithValues: all.map { ($0.code, $0) }
    )

    /// The five items used by the MVP `TodayView` when Claude's adaptive selector is
    /// unavailable (no API key, offline, response invalid). Deterministic fallback.
    public static let defaultRotation: [SymptomCode] = [
        .mood, .sleep, .anxiety, .rumination, .energy,
    ]

    /// `mood` is always present — it's the central-node hypothesis.
    public static let alwaysIncluded: SymptomCode = .mood
}
