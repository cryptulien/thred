import Foundation
import NaturalLanguage

struct NamedEntityRecognizer {

    struct Entity: Equatable {
        let range: Range<String.Index>
        let kind: Placeholder.Kind
        let value: String
    }

    func entities(in text: String) -> [Entity] {
        let tagger = NLTagger(tagSchemes: [.nameType])
        tagger.string = text
        let options: NLTagger.Options = [.omitWhitespace, .omitPunctuation, .joinNames]
        var results: [Entity] = []

        tagger.enumerateTags(
            in: text.startIndex..<text.endIndex,
            unit: .word,
            scheme: .nameType,
            options: options
        ) { tag, range in
            guard let tag else { return true }
            let kind: Placeholder.Kind? = switch tag {
                case .personalName: .person
                case .placeName: .place
                case .organizationName: .organisation
                default: nil
            }
            if let kind {
                // Skip matches that overlap an already-present placeholder.
                let token = String(text[range])
                if token.hasPrefix("[") && token.hasSuffix("]") { return true }
                results.append(Entity(range: range, kind: kind, value: token))
            }
            return true
        }
        return results
    }
}
