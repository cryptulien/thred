import Foundation
import Security

public protocol KeychainStore: Sendable {
    func read(account: String, service: String) throws -> Data?
    func write(_ data: Data, account: String, service: String) throws
    func delete(account: String, service: String) throws
}

public enum KeychainError: Error, Equatable {
    case unexpectedStatus(OSStatus)
    case itemNotFound
}

public struct SystemKeychainStore: KeychainStore {
    public init() {}

    public func read(account: String, service: String) throws -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: service,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        switch status {
        case errSecSuccess: return item as? Data
        case errSecItemNotFound: return nil
        default: throw KeychainError.unexpectedStatus(status)
        }
    }

    public func write(_ data: Data, account: String, service: String) throws {
        let attributes: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: service,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            kSecValueData as String: data,
        ]
        SecItemDelete(attributes as CFDictionary)
        let status = SecItemAdd(attributes as CFDictionary, nil)
        guard status == errSecSuccess else { throw KeychainError.unexpectedStatus(status) }
    }

    public func delete(account: String, service: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: service,
        ]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.unexpectedStatus(status)
        }
    }
}

public final class InMemoryKeychainStore: KeychainStore, @unchecked Sendable {
    private let lock = NSLock()
    private var storage: [String: Data] = [:]

    public init() {}

    private func key(_ account: String, _ service: String) -> String { "\(service)#\(account)" }

    public func read(account: String, service: String) throws -> Data? {
        lock.lock(); defer { lock.unlock() }
        return storage[key(account, service)]
    }

    public func write(_ data: Data, account: String, service: String) throws {
        lock.lock(); defer { lock.unlock() }
        storage[key(account, service)] = data
    }

    public func delete(account: String, service: String) throws {
        lock.lock(); defer { lock.unlock() }
        storage.removeValue(forKey: key(account, service))
    }
}
