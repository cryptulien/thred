import Foundation
import CryptoKit

public struct ShareEnvelope: Sendable {
    public var ciphertext: Data
    public let key: SymmetricKey
    public let nonce: Data

    public enum Failure: Error, Equatable {
        case sealFailed
        case openFailed
    }

    public init(ciphertext: Data, key: SymmetricKey, nonce: Data) {
        self.ciphertext = ciphertext
        self.key = key
        self.nonce = nonce
    }

    public static func seal(_ plaintext: Data) throws -> ShareEnvelope {
        let key = SymmetricKey(size: .bits256)
        let nonce = AES.GCM.Nonce()
        let sealed = try AES.GCM.seal(plaintext, using: key, nonce: nonce)
        guard let combined = sealed.combined else { throw Failure.sealFailed }
        return ShareEnvelope(ciphertext: combined, key: key, nonce: Data(nonce))
    }

    public static func open(_ envelope: ShareEnvelope) throws -> Data {
        do {
            let box = try AES.GCM.SealedBox(combined: envelope.ciphertext)
            return try AES.GCM.open(box, using: envelope.key)
        } catch {
            throw Failure.openFailed
        }
    }

    public var qrPayload: QRPayload {
        QRPayload(key: key, nonce: nonce)
    }
}
