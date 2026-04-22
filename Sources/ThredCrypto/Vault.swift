import Foundation
import CryptoKit

public final class Vault: @unchecked Sendable {
    public static let service = "health.thred.vault"
    public static let account = "primary-data-key"

    private let keychain: KeychainStore

    public init(keychain: KeychainStore = SystemKeychainStore()) throws {
        self.keychain = keychain
    }

    public func current() throws -> SymmetricKey {
        if let data = try keychain.read(account: Self.account, service: Self.service) {
            return SymmetricKey(data: data)
        }
        let fresh = SymmetricKey(size: .bits256)
        let bytes = fresh.withUnsafeBytes { Data($0) }
        try keychain.write(bytes, account: Self.account, service: Self.service)
        return fresh
    }

    public func rotate() throws {
        let fresh = SymmetricKey(size: .bits256)
        let bytes = fresh.withUnsafeBytes { Data($0) }
        try keychain.write(bytes, account: Self.account, service: Self.service)
    }

    public func destroy() throws {
        try keychain.delete(account: Self.account, service: Self.service)
    }
}
