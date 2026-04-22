import Foundation

public struct SanitisationResult: Sendable, Equatable {
    public let text: String
    public let replacements: [Placeholder: String]

    public init(text: String, replacements: [Placeholder: String]) {
        self.text = text
        self.replacements = replacements
    }
}

public struct Placeholder: Hashable, Sendable, CustomStringConvertible {
    public enum Kind: String, Sendable {
        case email = "EMAIL"
        case phone = "PHONE"
        case url = "URL"
        case address = "ADDRESS"
        case person = "PERSON"
        case place = "PLACE"
        case organisation = "ORG"
    }
    public let kind: Kind
    public let index: Int

    public init(kind: Kind, index: Int) {
        self.kind = kind
        self.index = index
    }

    public var description: String {
        String(format: "[%@-%02d]", kind.rawValue, index)
    }
}
