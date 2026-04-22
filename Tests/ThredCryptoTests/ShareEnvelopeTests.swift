import XCTest
import CryptoKit
@testable import ThredCrypto

final class ShareEnvelopeTests: XCTestCase {

    func test_sealAndOpenRoundTrip() throws {
        let payload = Data("weekly network snapshot".utf8)
        let sealed = try ShareEnvelope.seal(payload)
        XCTAssertNotEqual(sealed.ciphertext, payload, "ciphertext must differ from plaintext")

        let opened = try ShareEnvelope.open(sealed)
        XCTAssertEqual(opened, payload)
    }

    func test_tamperedCiphertextFailsToOpen() throws {
        let payload = Data("network snapshot".utf8)
        var sealed = try ShareEnvelope.seal(payload)
        // Flip a byte inside the ciphertext body (not the authentication tag trailer).
        sealed.ciphertext[8] ^= 0xFF
        XCTAssertThrowsError(try ShareEnvelope.open(sealed))
    }

    func test_qrPayloadRoundTrip() throws {
        let payload = Data("test".utf8)
        let sealed = try ShareEnvelope.seal(payload)
        let qr = sealed.qrPayload
        let decoded = try QRPayload.decode(qr.encoded)
        XCTAssertEqual(decoded, qr)
    }

    func test_malformedQRDecodeRejected() {
        XCTAssertThrowsError(try QRPayload.decode("not-a-qr"))
        XCTAssertThrowsError(try QRPayload.decode("thred-v1:only-one-half"))
        XCTAssertThrowsError(try QRPayload.decode("thred-v9:abc.def"))
    }
}
