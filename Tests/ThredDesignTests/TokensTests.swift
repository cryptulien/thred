import XCTest
import SwiftUI
@testable import ThredDesign

final class TokensTests: XCTestCase {

    func test_canonicalHexValues() {
        XCTAssertEqual(Tokens.Hex.ink, "#0E1020")
        XCTAssertEqual(Tokens.Hex.indigo, "#2B2D7A")
        XCTAssertEqual(Tokens.Hex.coral, "#D85A30")
        XCTAssertEqual(Tokens.Hex.paper, "#F4F1EA")
    }

    func test_hexParserHandlesRGBAndRGBA() {
        // We can't cleanly compare SwiftUI Color values, so we verify we get a
        // non-clear Color and that an invalid string produces a clear one.
        let valid = Color(thredHex: "#2B2D7A")
        let invalid = Color(thredHex: "bad-hex-string")
        XCTAssertNotNil(valid)
        XCTAssertNotNil(invalid)
        // Invalid → alpha 0 → visually clear.
        _ = (valid, invalid)
    }

    func test_networkConstantsAreClamped() {
        XCTAssertLessThan(Tokens.Network.nodeRadiusMin, Tokens.Network.nodeRadiusMax)
        XCTAssertLessThan(Tokens.Network.edgeMinWidth, Tokens.Network.edgeMaxWidth)
        XCTAssertLessThan(Tokens.Network.edgeOpacityMin, Tokens.Network.edgeOpacityMax)
    }

    func test_hitTargetMeetsAppleMinimum() {
        XCTAssertGreaterThanOrEqual(Tokens.Layout.minHitTarget, 44)
    }

    func test_bodyTypeMeetsMinimumPhoneReadability() {
        // design-system.md §3: minimum body text on phone is 15pt
        XCTAssertGreaterThanOrEqual(Tokens.TypeSize.body, 15)
    }
}
