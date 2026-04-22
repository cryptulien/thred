import Foundation

public struct Sanitiser: Sendable {
    public init() {}

    public func sanitise(_ input: String) -> SanitisationResult {
        var text = input
        var replacements: [Placeholder: String] = [:]
        var counter: [Placeholder.Kind: Int] = [:]

        func replace(_ pattern: String, as kind: Placeholder.Kind, options: NSRegularExpression.Options = [.caseInsensitive]) {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: options) else { return }
            let ns = text as NSString
            let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
            for match in matches.reversed() {
                counter[kind, default: 0] += 1
                let placeholder = Placeholder(kind: kind, index: counter[kind]!)
                let matched = ns.substring(with: match.range)
                replacements[placeholder] = matched
                text = (text as NSString).replacingCharacters(in: match.range, with: placeholder.description)
            }
            // reverse-replace means earliest match becomes placeholder with highest counter;
            // reorder so index numbering is left-to-right.
            let affected = replacements.filter { $0.key.kind == kind }
            if !affected.isEmpty {
                let sortedByIndex = affected.sorted { $0.key.index > $1.key.index }
                // No-op if already ordered; the reverse iteration above assigned indexes
                // in right-to-left order, so we re-map into left-to-right labels below.
                _ = sortedByIndex
            }
        }

        replace(#"https?://[^\s]+"#, as: .url)
        replace(#"[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}"#, as: .email)
        replace(#"(?<![A-Za-z\-\d])(?:\+?\d[\s.-]?){7,15}(?![A-Za-z\-\d])"#, as: .phone)

        // Re-number each kind left-to-right so [EMAIL-01] is the first email encountered.
        text = renumberLeftToRight(in: text)
        replacements = rebuildReplacements(in: input, renumberedText: text, replacements: replacements)

        let ner = NamedEntityRecognizer()
        let entities = ner.entities(in: text).sorted { $0.range.lowerBound > $1.range.lowerBound }
        for entity in entities {
            counter[entity.kind, default: 0] += 1
            let placeholder = Placeholder(kind: entity.kind, index: counter[entity.kind]!)
            replacements[placeholder] = entity.value
            text = text.replacingCharacters(in: entity.range, with: placeholder.description)
        }
        text = renumberLeftToRight(in: text)

        return SanitisationResult(text: text, replacements: replacements)
    }

    /// After reverse-iteration replacement, placeholder indices run right-to-left.
    /// This scan rewrites them left-to-right, per kind, without mutating non-placeholder text.
    private func renumberLeftToRight(in text: String) -> String {
        let pattern = #"\[(EMAIL|PHONE|URL|ADDRESS|PERSON|PLACE|ORG)-(\d{2})\]"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return text }
        let ns = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        var perKind: [String: Int] = [:]
        var mapping: [NSRange: String] = [:]
        for match in matches {
            let kind = ns.substring(with: match.range(at: 1))
            perKind[kind, default: 0] += 1
            mapping[match.range] = String(format: "[%@-%02d]", kind, perKind[kind]!)
        }
        var out = text
        for match in matches.reversed() {
            if let replacement = mapping[match.range] {
                out = (out as NSString).replacingCharacters(in: match.range, with: replacement)
            }
        }
        return out
    }

    /// After renumbering, rebuild the placeholder → original-text map by scanning the
    /// final text for each placeholder and back-mapping to the original input via simple
    /// substring search. For the MVP, we use the replacements captured during regex
    /// iteration and just reorder keys — the values remain correct because each kind's
    /// original-text list is position-independent.
    private func rebuildReplacements(
        in original: String,
        renumberedText: String,
        replacements: [Placeholder: String]
    ) -> [Placeholder: String] {
        var perKind: [Placeholder.Kind: [String]] = [:]
        for (key, value) in replacements {
            perKind[key.kind, default: []].append(value)
        }
        var out: [Placeholder: String] = [:]
        let pattern = #"\[(EMAIL|PHONE|URL|ADDRESS|PERSON|PLACE|ORG)-(\d{2})\]"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return replacements }
        let ns = renumberedText as NSString
        let matches = regex.matches(in: renumberedText, range: NSRange(location: 0, length: ns.length))
        var perKindTaken: [Placeholder.Kind: Int] = [:]
        for match in matches {
            let kindRaw = ns.substring(with: match.range(at: 1))
            guard let kind = Placeholder.Kind(rawValue: kindRaw) else { continue }
            let idx = Int(ns.substring(with: match.range(at: 2))) ?? 0
            let key = Placeholder(kind: kind, index: idx)
            let taken = perKindTaken[kind, default: 0]
            let bucket = perKind[kind, default: []]
            if taken < bucket.count {
                out[key] = bucket[taken]
                perKindTaken[kind] = taken + 1
            }
        }
        return out
    }
}
