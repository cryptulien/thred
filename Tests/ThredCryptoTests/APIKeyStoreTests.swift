import XCTest
@testable import ThredCrypto

final class APIKeyStoreTests: XCTestCase {

    func test_roundTripSaveLoad() throws {
        let keychain = InMemoryKeychainStore()
        let store = APIKeyStore(keychain: keychain)
        XCTAssertNil(try store.loadAnthropic())
        try store.saveAnthropic("sk-ant-abc123")
        XCTAssertEqual(try store.loadAnthropic(), "sk-ant-abc123")
    }

    func test_trimsWhitespaceOnSave() throws {
        let keychain = InMemoryKeychainStore()
        let store = APIKeyStore(keychain: keychain)
        try store.saveAnthropic("  sk-ant-abc123\n")
        XCTAssertEqual(try store.loadAnthropic(), "sk-ant-abc123")
    }

    func test_rejectsEmptyKey() {
        let store = APIKeyStore(keychain: InMemoryKeychainStore())
        XCTAssertThrowsError(try store.saveAnthropic("")) { error in
            XCTAssertEqual(error as? APIKeyStore.Failure, .empty)
        }
        XCTAssertThrowsError(try store.saveAnthropic("   ")) { error in
            XCTAssertEqual(error as? APIKeyStore.Failure, .empty)
        }
    }

    func test_deleteClearsKey() throws {
        let keychain = InMemoryKeychainStore()
        let store = APIKeyStore(keychain: keychain)
        try store.saveAnthropic("sk-ant-abc123")
        try store.deleteAnthropic()
        XCTAssertNil(try store.loadAnthropic())
    }
}
