import XCTest
import CryptoKit
@testable import ThredCrypto

final class VaultTests: XCTestCase {

    func test_vaultGeneratesKeyOnFirstRead() throws {
        let store = InMemoryKeychainStore()
        let vault = try Vault(keychain: store)
        let key = try vault.current()
        XCTAssertEqual(key.bitCount, 256)

        let again = try vault.current()
        XCTAssertEqual(
            key.withUnsafeBytes { Data($0) },
            again.withUnsafeBytes { Data($0) }
        )
    }

    func test_vaultRotateProducesDifferentKey() throws {
        let store = InMemoryKeychainStore()
        let vault = try Vault(keychain: store)
        let k1 = try vault.current().withUnsafeBytes { Data($0) }
        try vault.rotate()
        let k2 = try vault.current().withUnsafeBytes { Data($0) }
        XCTAssertNotEqual(k1, k2)
    }

    func test_vaultDestroyRemovesKey() throws {
        let store = InMemoryKeychainStore()
        let vault = try Vault(keychain: store)
        _ = try vault.current()
        try vault.destroy()
        let leftover = try store.read(account: Vault.account, service: Vault.service)
        XCTAssertNil(leftover)
    }
}
