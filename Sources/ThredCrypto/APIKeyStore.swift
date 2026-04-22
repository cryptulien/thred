import Foundation

/// Keychain-backed storage for the Anthropic API key. Separate from `Vault`
/// so that rotating the data-encryption key (rare, destructive) doesn't touch
/// the API key (common, user-entered).
public struct APIKeyStore: Sendable {
    public static let service = "health.thred.apikeys"
    public static let anthropicAccount = "anthropic"

    private let keychain: KeychainStore

    public init(keychain: KeychainStore = SystemKeychainStore()) {
        self.keychain = keychain
    }

    public func loadAnthropic() throws -> String? {
        try load(account: Self.anthropicAccount)
    }

    public func saveAnthropic(_ key: String) throws {
        try save(key, account: Self.anthropicAccount)
    }

    public func deleteAnthropic() throws {
        try keychain.delete(account: Self.anthropicAccount, service: Self.service)
    }

    // MARK: — Generic helpers (in case we add another provider later)

    func load(account: String) throws -> String? {
        guard let data = try keychain.read(account: account, service: Self.service) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func save(_ value: String, account: String) throws {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw Failure.empty }
        let data = Data(trimmed.utf8)
        try keychain.write(data, account: account, service: Self.service)
    }

    public enum Failure: Error, Equatable {
        case empty
    }
}
