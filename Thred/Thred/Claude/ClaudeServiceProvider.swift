import Foundation
import ThredCrypto
import ThredLLM

/// App-level singleton that hands out a sanitised Claude client pulled from the
/// Keychain-stored API key. If the key is absent, `client()` returns nil so
/// call sites can degrade gracefully (a message pointing the user at Settings).
///
/// The sanitised wrapper is re-created on every request so a key rotation is
/// picked up immediately — cheap, `URLSession.shared` is reused underneath.
public struct ClaudeServiceProvider: Sendable {

    public static let shared = ClaudeServiceProvider()

    private let keys: APIKeyStore

    public init(keys: APIKeyStore = APIKeyStore()) {
        self.keys = keys
    }

    public var hasAPIKey: Bool {
        (try? keys.loadAnthropic()) != nil && (try? keys.loadAnthropic()).flatMap { $0.isEmpty ? nil : $0 } != nil
    }

    public func client() -> ClaudeClient? {
        guard let key = try? keys.loadAnthropic(), !key.isEmpty else { return nil }
        let live = AnthropicAPIClient(apiKeyProvider: { key })
        return SanitisedClaudeClient(inner: live)
    }
}
