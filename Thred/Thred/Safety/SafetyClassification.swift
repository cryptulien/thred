import Foundation
import ThredLLM

/// Wraps the Claude `SafetyClassifier` prompt. Only invoked after the
/// on-device `SafetyPreFilter` trips — this keeps API cost bounded and limits
/// how much text ever leaves the device.
enum SafetyClassification {

    enum Severity: String, Decodable, Sendable {
        case none
        case passive
        case activeNoPlan = "active_no_plan"
        case activeWithPlan = "active_with_plan"
        case activeWithIntent = "active_with_intent"
    }

    struct Result: Decodable, Sendable {
        let severity: Severity
        let markers: [String]
    }

    enum Failure: Error { case missingClient, malformed, api(Error) }

    static func classify(_ journalText: String, client: ClaudeClient?) async throws -> Result {
        guard let client else { throw Failure.missingClient }
        let prompt: String
        do { prompt = try PromptLoader.load(.safetyClassifier) }
        catch { throw Failure.malformed }

        let raw: String
        do {
            raw = try await client.generate(prompt: prompt, userText: journalText)
        } catch {
            throw Failure.api(error)
        }

        let cleaned = stripFences(raw)
        guard let data = cleaned.data(using: .utf8),
              let result = try? JSONDecoder().decode(Result.self, from: data) else {
            throw Failure.malformed
        }
        return result
    }

    private static func stripFences(_ text: String) -> String {
        var t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.hasPrefix("```") {
            if let firstNewline = t.firstIndex(of: "\n") {
                t = String(t[t.index(after: firstNewline)...])
            }
            if t.hasSuffix("```") {
                t = String(t.dropLast(3))
            }
        }
        return t.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
