import XCTest
@testable import ThredEngine

final class CentralityTests: XCTestCase {

    // Adjacency for a star graph with hub at index 0, 4 leaves.
    var star: [[Double]] {
        var m = Array(repeating: Array(repeating: 0.0, count: 5), count: 5)
        for i in 1..<5 {
            m[0][i] = 0.8
            m[i][0] = 0.8
        }
        return m
    }

    func test_strengthCentralityForStarGraph() {
        let s = Centrality.strength(star)
        XCTAssertEqual(s[0], 3.2, accuracy: 1e-9, "hub should have strength 4 * 0.8")
        for i in 1..<5 { XCTAssertEqual(s[i], 0.8, accuracy: 1e-9) }
    }

    func test_closenessCentralityPutsHubFirst() {
        let c = Centrality.closeness(star)
        XCTAssertEqual(c.count, 5)
        for i in 1..<5 { XCTAssertGreaterThan(c[0], c[i]) }
    }

    func test_betweennessHubHasHighest() {
        let b = Centrality.betweenness(star)
        XCTAssertEqual(b.count, 5)
        for i in 1..<5 { XCTAssertGreaterThan(b[0], b[i]) }
    }

    func test_bridgeDetectionFindsConnector() {
        // Two triangles joined by a single connector node (index 3).
        let p = 7
        var m = Array(repeating: Array(repeating: 0.0, count: p), count: p)
        let edges: [(Int, Int, Double)] = [
            (0, 1, 0.6), (1, 2, 0.6), (0, 2, 0.6),
            (4, 5, 0.6), (5, 6, 0.6), (4, 6, 0.6),
            (2, 3, 0.5), (3, 4, 0.5),
            // give node 3 a third neighbour so it satisfies the ≥3 degree filter
            (3, 0, 0.3),
        ]
        for (i, j, w) in edges { m[i][j] = w; m[j][i] = w }
        let bridges = Bridges.identify(m, top: 2)
        XCTAssertTrue(bridges.contains(3), "node 3 is the connector, must be identified as a bridge (got \(bridges))")
    }

    func test_isolatedNodeHasZeroCloseness() {
        let p = 4
        var m = Array(repeating: Array(repeating: 0.0, count: p), count: p)
        m[0][1] = 0.5; m[1][0] = 0.5
        m[1][2] = 0.5; m[2][1] = 0.5
        // node 3 has no edges
        let c = Centrality.closeness(m)
        XCTAssertEqual(c[3], 0.0)
    }
}
