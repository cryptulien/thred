import XCTest
@testable import ThredPersistence

final class ModelsTests: XCTestCase {

    func test_symptomCodeDecodesFromRawString() throws {
        let json = #""mood""#.data(using: .utf8)!
        let code = try JSONDecoder().decode(SymptomCode.self, from: json)
        XCTAssertEqual(code, .mood)
    }

    func test_checkInCodableRoundtrip() throws {
        let original = CheckIn(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            timestamp: Date(timeIntervalSince1970: 1_714_000_000),
            scores: [.mood: 6.5, .sleep: 4.0, .rumination: 7.0],
            lifeEvent: .work,
            journal: "Thought about tomorrow."
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(original)
        let decoded = try JSONDecoder().decode(CheckIn.self, from: data)
        XCTAssertEqual(decoded, original)
    }

    func test_networkSnapshotCarriesEdgesAndCentrality() throws {
        let edge = NetworkEdge(from: .mood, to: .sleep, weight: -0.42, lag: 1, confidence: 0.8)
        let node = NetworkNode(code: .mood, label: "Mood")
        let snap = NetworkSnapshot(
            estimatedAt: Date(timeIntervalSince1970: 1_714_000_000),
            window: DateInterval(start: Date(timeIntervalSince1970: 0), duration: 86_400 * 14),
            nodes: [node],
            edges: [edge],
            centrality: [.mood: 1.2],
            bridges: [.mood],
            interpretation: "Mood is the hub."
        )
        let data = try JSONEncoder().encode(snap)
        let decoded = try JSONDecoder().decode(NetworkSnapshot.self, from: data)
        XCTAssertEqual(decoded, snap)
    }

    func test_scoresAreClampedOnInit() {
        let check = CheckIn(
            id: UUID(),
            timestamp: Date(),
            scores: [.mood: 42.0, .sleep: -5.0],
            lifeEvent: nil,
            journal: nil
        )
        XCTAssertEqual(check.scores[.mood], 10.0)
        XCTAssertEqual(check.scores[.sleep], 0.0)
    }

    func test_shareEventJSONShapeUsesSnakeCase() throws {
        let event = ShareEvent(
            createdAt: Date(timeIntervalSince1970: 1_714_000_000),
            recipientHint: "Dr Miller",
            expiresAt: Date(timeIntervalSince1970: 1_714_000_000 + 86_400),
            includedItems: [.network, .trends, .lifeEvents],
            encryptionKeyID: "keychain-ref-1"
        )
        let data = try JSONEncoder().encode(event)
        let json = String(data: data, encoding: .utf8) ?? ""
        XCTAssertTrue(json.contains("\"created_at\""))
        XCTAssertTrue(json.contains("\"recipient_hint\""))
        XCTAssertTrue(json.contains("\"expires_at\""))
        XCTAssertTrue(json.contains("\"included_items\""))
        XCTAssertTrue(json.contains("\"encryption_key_id\""))
        XCTAssertTrue(json.contains("\"life_events\""))
    }
}
