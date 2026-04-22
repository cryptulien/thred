import XCTest
@testable import ThredSanitiser

final class SanitiserTests: XCTestCase {

    func test_stripsEmailsAndPhones() throws {
        let input = "Contact me at julien@example.com or +33 6 12 34 56 78 later."
        let result = Sanitiser().sanitise(input)
        XCTAssertFalse(result.text.contains("julien@example.com"))
        XCTAssertFalse(result.text.contains("+33 6 12 34 56 78"))
        XCTAssertTrue(result.text.contains("[EMAIL-01]"))
        XCTAssertTrue(result.text.contains("[PHONE-01]"))
    }

    func test_stripsURLs() throws {
        let input = "See https://thred.health/security for the threat model."
        let result = Sanitiser().sanitise(input)
        XCTAssertFalse(result.text.contains("https://thred.health"))
        XCTAssertTrue(result.text.contains("[URL-01]"))
    }

    func test_redactsPersonAndPlaceNames() throws {
        let input = "I had dinner with Marie in Paris. She works at Sanofi."
        let result = Sanitiser().sanitise(input)
        // NER coverage varies by locale model; the floor is that at least PERSON or PLACE
        // gets caught. We assert that the specific names are removed AND at least one
        // placeholder of the relevant kind appears.
        XCTAssertFalse(result.text.contains("Marie"), "Marie must be stripped")
        let hasPersonPlaceholder = result.text.contains("[PERSON-01]")
        let hasPlaceOrOrgPlaceholder = result.text.contains("[PLACE-")
            || result.text.contains("[ORG-")
        XCTAssertTrue(hasPersonPlaceholder, "person name must be replaced")
        XCTAssertTrue(hasPlaceOrOrgPlaceholder, "at least one of Paris/Sanofi must be tagged")
    }

    func test_numberingIsStableLeftToRight() throws {
        let input = "First Marie, then another Marie, then Julie."
        let result = Sanitiser().sanitise(input)
        // Three distinct person mentions → PERSON-01, PERSON-02, PERSON-03 in order.
        guard let firstIdx = result.text.range(of: "[PERSON-01]"),
              let secondIdx = result.text.range(of: "[PERSON-02]"),
              let thirdIdx = result.text.range(of: "[PERSON-03]") else {
            return XCTFail("all three person placeholders must appear (got: \(result.text))")
        }
        XCTAssertLessThan(firstIdx.lowerBound, secondIdx.lowerBound)
        XCTAssertLessThan(secondIdx.lowerBound, thirdIdx.lowerBound)
    }

    func test_sanitisationIsIdempotent() throws {
        let input = "Email julien@example.com, met Marie in Paris yesterday."
        let once = Sanitiser().sanitise(input).text
        let twice = Sanitiser().sanitise(once).text
        XCTAssertEqual(once, twice, "sanitising an already-sanitised string must be a no-op")
    }

    func test_emptyInputRoundTrips() throws {
        let result = Sanitiser().sanitise("")
        XCTAssertEqual(result.text, "")
        XCTAssertTrue(result.replacements.isEmpty)
    }

    func test_replacementMapContainsOriginals() throws {
        let input = "Mail me at julien@example.com."
        let result = Sanitiser().sanitise(input)
        let originalEmailPresent = result.replacements.values.contains("julien@example.com")
        XCTAssertTrue(originalEmailPresent, "replacement map must retain the original value for in-memory re-hydration")
    }
}
