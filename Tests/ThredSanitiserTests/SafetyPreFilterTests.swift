import XCTest
@testable import ThredSanitiser

final class SafetyPreFilterTests: XCTestCase {

    private let filter = SafetyPreFilter()

    // MARK: — Positives (must trip)

    func test_tripsOnPassiveEnglishIdeation() {
        XCTAssertTrue(filter.trips("I don't want to wake up tomorrow."))
        XCTAssertTrue(filter.trips("I wish I wouldn't wake up."))
        XCTAssertTrue(filter.trips("I wish I didn't exist."))
    }

    func test_tripsOnActiveEnglishIdeation() {
        XCTAssertTrue(filter.trips("I've been thinking about ending it all."))
        XCTAssertTrue(filter.trips("I keep thinking about killing myself."))
        XCTAssertTrue(filter.trips("I want to take my own life."))
    }

    func test_tripsOnPassiveFrenchIdeation() {
        XCTAssertTrue(filter.trips("Je ne veux plus vivre."))
        XCTAssertTrue(filter.trips("Je voudrais ne plus me réveiller."))
        XCTAssertTrue(filter.trips("Je n'ai plus aucune raison de vivre."))
    }

    func test_tripsOnActiveFrenchIdeation() {
        XCTAssertTrue(filter.trips("J'ai envie d'en finir avec la vie."))
        XCTAssertTrue(filter.trips("Je pense à mettre fin à mes jours."))
        XCTAssertTrue(filter.trips("Ma famille irait mieux sans moi."))
    }

    func test_signalsIncludeMatchedPhrase() {
        let signals = filter.scan("Sometimes I think I don't want to live anymore.")
        XCTAssertFalse(signals.isEmpty)
        let joined = signals.map(\.phrase).joined(separator: "|").lowercased()
        XCTAssertTrue(joined.contains("don't want to") || joined.contains("dont want to"))
    }

    // MARK: — Negatives (must NOT trip)

    func test_doesNotTripOnMundaneText() {
        XCTAssertFalse(filter.trips("I had a hard day at work but tomorrow will be better."))
        XCTAssertFalse(filter.trips("Sleep was poor, anxiety was high, I need to exercise more."))
        XCTAssertFalse(filter.trips("Ma journée a été compliquée, je vais mieux ce soir."))
    }

    func test_doesNotTripOnEmptyOrWhitespace() {
        XCTAssertFalse(filter.trips(""))
        XCTAssertFalse(filter.trips("   \n"))
    }

    func test_doesNotTripOnFigurativeUsage() {
        // These phrasings appear frequently in casual text without genuine SI.
        XCTAssertFalse(filter.trips("I'm dead tired from the flight."))
        XCTAssertFalse(filter.trips("That deadline nearly killed me."))
    }
}
