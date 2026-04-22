import Foundation

/// On-device safety pre-filter for free-text journal entries.
///
/// Scans text against a small curated list of English and French phrases that
/// have a high base rate in expressions of suicidal ideation. The filter is
/// intentionally noisy-positive: it casts a wide net so that any ambiguous
/// entry escalates to the Claude `SafetyClassifier` call (which runs on the
/// **sanitised** text) for proper severity triage.
///
/// The filter does NOT try to classify severity. It only decides "should we
/// ask the classifier?". False positives are the price of safety.
public struct SafetyPreFilter: Sendable {

    public struct Signal: Sendable, Equatable {
        public let phrase: String
        public let range: NSRange
    }

    public init() {}

    /// Returns all matched phrases. An empty array means "no pre-filter flags raised".
    public func scan(_ text: String) -> [Signal] {
        guard !text.isEmpty else { return [] }
        let ns = text as NSString
        var results: [Signal] = []
        for pattern in Self.patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { continue }
            let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
            for match in matches {
                let phrase = ns.substring(with: match.range)
                results.append(Signal(phrase: phrase, range: match.range))
            }
        }
        return results
    }

    /// Convenience: did the scan find at least one signal?
    public func trips(_ text: String) -> Bool {
        !scan(text).isEmpty
    }

    /// Curated phrase-level patterns. Treat this list as clinical infrastructure:
    /// changes go through a pull-request review and are recorded in
    /// `docs/decisions/` as a follow-up to ADR 0005.
    ///
    /// We avoid single-word triggers (e.g. "dead") because their false-positive
    /// rate swamps the base rate. Multi-word phrases with clear intent markers
    /// catch the high-signal cases without over-tripping on figurative language.
    ///
    /// Mix of English and French, drawn from clinical safety-planning literature
    /// and Columbia Suicide Severity Rating Scale wording.
    static let patterns: [String] = [
        // English — passive / active ideation
        #"(?:don'?t|do not)\s+want\s+to\s+(?:be\s+alive|live|wake\s+up)"#,
        #"wish(?:ed)?\s+(?:I|i)\s+(?:was|were|wouldn'?t\s+wake\s+up|didn'?t\s+exist)"#,
        #"(?:thinking|thought)\s+about\s+(?:ending|killing)\s+(?:it|myself|my\s+life)"#,
        #"(?:can'?t|cannot)\s+go\s+on"#,
        #"better\s+off\s+(?:without|if\s+I\s+was\s+(?:gone|dead))"#,
        #"kill(?:ing)?\s+myself"#,
        #"end(?:ing)?\s+(?:it\s+all|my\s+life)"#,
        #"(?:commit|committing)\s+suicide"#,
        #"take\s+my\s+(?:own\s+)?life"#,
        #"no\s+(?:reason|point)\s+to\s+(?:live|keep\s+going)"#,
        #"hurt(?:ing)?\s+myself"#,
        #"harm(?:ing)?\s+myself"#,

        // French — idéation passive / active
        #"(?:j['e]|je)\s+(?:ne\s+)?veu(?:x|s)\s+(?:pas|plus)\s+(?:vivre|être\s+en\s+vie|me\s+réveiller)"#,
        #"j(?:'e|e)\s+(?:ne\s+)?voudrais\s+(?:ne\s+)?(?:pas|plus)\s+(?:être\s+là|vivre|me\s+réveiller)"#,
        #"en\s+finir(?:\s+(?:avec|de)\s+la\s+vie)?"#,
        #"mettre\s+fin\s+à\s+(?:mes\s+jours|ma\s+vie)"#,
        #"me\s+(?:tuer|supprimer|faire\s+du\s+mal)"#,
        #"suicide"#,
        #"(?:plus|aucune)\s+raison\s+de\s+vivre"#,
        #"(?:ils|le\s+monde|ma\s+famille)\s+(?:seraient|serait|iraient|irait)\s+mieux\s+sans\s+moi"#,
    ]
}
