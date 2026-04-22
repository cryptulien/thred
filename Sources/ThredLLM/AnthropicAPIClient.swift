import Foundation

public struct AnthropicAPIClient: ClaudeClient {
    public enum Failure: Error, Equatable {
        case missingAPIKey
        case httpStatus(Int)
        case malformedResponse
    }

    private let apiKeyProvider: @Sendable () -> String?
    private let model: String
    private let maxTokens: Int
    private let session: URLSession
    private let endpoint: URL

    public init(
        apiKeyProvider: @escaping @Sendable () -> String?,
        model: String = "claude-sonnet-4-6",
        maxTokens: Int = 1024,
        session: URLSession = .shared,
        endpoint: URL = URL(string: "https://api.anthropic.com/v1/messages")!
    ) {
        self.apiKeyProvider = apiKeyProvider
        self.model = model
        self.maxTokens = maxTokens
        self.session = session
        self.endpoint = endpoint
    }

    public func generate(prompt: String, userText: String) async throws -> String {
        guard let apiKey = apiKeyProvider(), !apiKey.isEmpty else { throw Failure.missingAPIKey }
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        let payload: [String: Any] = [
            "model": model,
            "max_tokens": maxTokens,
            "system": prompt,
            "messages": [["role": "user", "content": userText]],
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw Failure.malformedResponse }
        guard (200..<300).contains(http.statusCode) else { throw Failure.httpStatus(http.statusCode) }

        let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let contents = obj?["content"] as? [[String: Any]]
        guard let first = contents?.first, let text = first["text"] as? String else {
            throw Failure.malformedResponse
        }
        return text
    }
}
