import Foundation
import ThredSanitiser

public protocol ClaudeClient: Sendable {
    func generate(prompt: String, userText: String) async throws -> String
}

public struct SanitisedClaudeClient: ClaudeClient {
    private let inner: ClaudeClient
    private let sanitiser: Sanitiser

    public init(inner: ClaudeClient, sanitiser: Sanitiser = Sanitiser()) {
        self.inner = inner
        self.sanitiser = sanitiser
    }

    public func generate(prompt: String, userText: String) async throws -> String {
        let sanitised = sanitiser.sanitise(userText).text
        return try await inner.generate(prompt: prompt, userText: sanitised)
    }
}
