import Foundation

public enum PromptName: String, CaseIterable, Sendable {
    case adaptiveItemSelector = "AdaptiveItemSelector"
    case networkInterpreter = "NetworkInterpreter"
    case journalEntityExtractor = "JournalEntityExtractor"
    case preConsultReportWriter = "PreConsultReportWriter"
    case safetyClassifier = "SafetyClassifier"
}

public enum PromptLoader {
    public enum Failure: Error, Equatable { case promptNotFound(String) }

    public static func load(_ name: PromptName) throws -> String {
        try load(name, bundle: .module)
    }

    public static func load(_ name: PromptName, bundle: Bundle) throws -> String {
        if let url = bundle.url(forResource: name.rawValue, withExtension: "md", subdirectory: "Prompts")
            ?? bundle.url(forResource: name.rawValue, withExtension: "md") {
            return try String(contentsOf: url, encoding: .utf8)
        }
        throw Failure.promptNotFound(name.rawValue)
    }
}
