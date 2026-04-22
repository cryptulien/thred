import XCTest
@testable import ThredEngine

final class MLVarTests: XCTestCase {

    func test_mlVarRecoversStrongLag1Coupling() {
        var rng = SystemRandomNumberGenerator()
        let T = 400
        var mood = Array(repeating: 0.0, count: T)
        var sleep = Array(repeating: 0.0, count: T)
        var rumination = Array(repeating: 0.0, count: T)
        for t in 1..<T {
            sleep[t] = 0.2 * sleep[t - 1] + Double.random(in: -0.5...0.5, using: &rng)
            mood[t] = 0.7 * sleep[t - 1] + Double.random(in: -0.2...0.2, using: &rng)
            rumination[t] = -0.4 * mood[t - 1] + Double.random(in: -0.3...0.3, using: &rng)
        }
        var x: [[Double]] = []
        for t in 0..<T { x.append([mood[t], sleep[t], rumination[t]]) }

        let result = MLVar.estimate(x)
        XCTAssertEqual(result.temporal.count, 3)
        XCTAssertEqual(result.contemporaneous.count, 3)

        // sleep (idx 1) → mood (idx 0): expect positive lag coefficient
        XCTAssertGreaterThan(result.temporal[0][1], 0.2, "sleep→mood lag-1 should be positive and material")
        // mood (idx 0) → rumination (idx 2): expect negative lag coefficient
        XCTAssertLessThan(result.temporal[2][0], -0.1, "mood→rumination lag-1 should be negative")
    }

    func test_mlVarCompletesWithinBudget() {
        var rng = SystemRandomNumberGenerator()
        let T = 100, p = 6
        var x: [[Double]] = []
        for _ in 0..<T {
            x.append((0..<p).map { _ in Double.random(in: -1...1, using: &rng) })
        }
        let start = Date()
        _ = MLVar.estimate(x)
        let elapsed = Date().timeIntervalSince(start)
        XCTAssertLessThan(elapsed, 2.0, "CLI run on macOS; device target is 200 ms on iPhone 15")
    }

    func test_mlVarPartialCorrelationIsSymmetric() {
        var rng = SystemRandomNumberGenerator()
        let T = 80, p = 4
        var x: [[Double]] = []
        for _ in 0..<T {
            x.append((0..<p).map { _ in Double.random(in: -1...1, using: &rng) })
        }
        let result = MLVar.estimate(x)
        for i in 0..<p {
            for j in 0..<p {
                XCTAssertEqual(result.contemporaneous[i][j], result.contemporaneous[j][i], accuracy: 1e-9)
            }
        }
    }
}
