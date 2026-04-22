import Foundation
import CryptoKit

public struct QRPayload: Sendable, Equatable {
    public let key: SymmetricKey
    public let nonce: Data

    public init(key: SymmetricKey, nonce: Data) {
        self.key = key
        self.nonce = nonce
    }

    public var encoded: String {
        let keyBytes = key.withUnsafeBytes { Data($0) }
        return "thred-v1:\(keyBytes.base64URLEncodedString()).\(nonce.base64URLEncodedString())"
    }

    public enum DecodeError: Error, Equatable { case malformed }

    public static func decode(_ string: String) throws -> QRPayload {
        let parts = string.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false)
        guard parts.count == 2, parts[0] == "thred-v1" else { throw DecodeError.malformed }
        let halves = parts[1].split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        guard halves.count == 2,
              let keyData = Data(base64URLEncoded: String(halves[0])),
              !keyData.isEmpty,
              let nonce = Data(base64URLEncoded: String(halves[1])),
              !nonce.isEmpty else {
            throw DecodeError.malformed
        }
        return QRPayload(key: SymmetricKey(data: keyData), nonce: nonce)
    }

    public static func == (lhs: QRPayload, rhs: QRPayload) -> Bool {
        let lk = lhs.key.withUnsafeBytes { Data($0) }
        let rk = rhs.key.withUnsafeBytes { Data($0) }
        return lk == rk && lhs.nonce == rhs.nonce
    }
}

extension Data {
    fileprivate func base64URLEncodedString() -> String {
        base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    fileprivate init?(base64URLEncoded: String) {
        var s = base64URLEncoded
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        while s.count % 4 != 0 { s += "=" }
        self.init(base64Encoded: s)
    }
}
