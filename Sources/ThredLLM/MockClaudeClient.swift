import Foundation

public final class MockClaudeClient: ClaudeClient, @unchecked Sendable {
    private let lock = NSLock()
    private var _lastSent: String?
    private var _lastPrompt: String?
    private var _stubbedResponse: String

    public init(stubbedResponse: String = "ok") {
        self._stubbedResponse = stubbedResponse
    }

    public var lastSent: String? {
        lock.withLock { _lastSent }
    }

    public var lastPrompt: String? {
        lock.withLock { _lastPrompt }
    }

    public var stubbedResponse: String {
        get { lock.withLock { _stubbedResponse } }
        set { lock.withLock { _stubbedResponse = newValue } }
    }

    public func generate(prompt: String, userText: String) async throws -> String {
        lock.withLock {
            _lastPrompt = prompt
            _lastSent = userText
            return _stubbedResponse
        }
    }
}
