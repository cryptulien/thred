import XCTest
@testable import ThredLLM
import ThredSanitiser

final class SanitisedClientTests: XCTestCase {

    func test_sanitisedClientStripsBeforeSend() async throws {
        let inner = MockClaudeClient()
        let client = SanitisedClaudeClient(inner: inner)
        let answer = try await client.generate(
            prompt: "system",
            userText: "My email is julien@example.com and my wife Marie is home."
        )
        let sent = inner.lastSent ?? ""
        XCTAssertFalse(sent.contains("julien@example.com"), "email must not reach inner client")
        XCTAssertFalse(sent.contains("Marie"), "person name must not reach inner client")
        XCTAssertTrue(sent.contains("[EMAIL-01]"))
        XCTAssertEqual(answer, "ok")
    }

    func test_sanitisedClientPassesEmptyTextUnchanged() async throws {
        let inner = MockClaudeClient()
        _ = try await SanitisedClaudeClient(inner: inner).generate(prompt: "system", userText: "")
        XCTAssertEqual(inner.lastSent, "")
    }

    func test_sanitisedClientPreservesPromptExactly() async throws {
        let inner = MockClaudeClient()
        let prompt = "You are a network-theory assistant. Return JSON only."
        _ = try await SanitisedClaudeClient(inner: inner).generate(prompt: prompt, userText: "hello")
        XCTAssertEqual(inner.lastPrompt, prompt)
    }

    func test_anthropicAPIClientRejectsEmptyKey() async throws {
        let client = AnthropicAPIClient(apiKeyProvider: { "" })
        do {
            _ = try await client.generate(prompt: "x", userText: "y")
            XCTFail("should have thrown")
        } catch AnthropicAPIClient.Failure.missingAPIKey {
            // expected
        } catch {
            XCTFail("unexpected error: \(error)")
        }
    }
}
