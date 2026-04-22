import XCTest
@testable import ThredEngine

final class LassoRegressionTests: XCTestCase {

    func test_lassoRecoversSparseGroundTruth() {
        var rng = SystemRandomNumberGenerator()
        let n = 200
        var xs: [[Double]] = []
        var ys: [Double] = []
        for _ in 0..<n {
            let x1 = Double.random(in: -1...1, using: &rng)
            let x2 = Double.random(in: -1...1, using: &rng)
            let x3 = Double.random(in: -1...1, using: &rng)
            xs.append([x1, x2, x3])
            let noise = Double.random(in: -0.05...0.05, using: &rng)
            ys.append(2.0 * x1 + noise)
        }
        let beta = LassoRegression.fit(x: xs, y: ys, lambda: 0.05, maxIterations: 500, tolerance: 1e-6)
        XCTAssertEqual(beta.coefficients[0], 2.0, accuracy: 0.1)
        XCTAssertEqual(beta.coefficients[1], 0.0, accuracy: 0.1)
        XCTAssertEqual(beta.coefficients[2], 0.0, accuracy: 0.1)
    }

    func test_lassoReturnsAllZeroForLargeLambda() {
        var rng = SystemRandomNumberGenerator()
        let xs: [[Double]] = (0..<50).map { _ in
            [Double.random(in: -1...1, using: &rng),
             Double.random(in: -1...1, using: &rng),
             Double.random(in: -1...1, using: &rng)]
        }
        let ys: [Double] = xs.map { 2.0 * $0[0] + 1.0 * $0[1] + 0.5 * $0[2] }
        let beta = LassoRegression.fit(x: xs, y: ys, lambda: 1e6, maxIterations: 500, tolerance: 1e-6)
        for c in beta.coefficients { XCTAssertEqual(c, 0.0, accuracy: 1e-9) }
    }

    func test_bicGridSelectsLowerLambdaForRichSignal() {
        var rng = SystemRandomNumberGenerator()
        let n = 200
        var xs: [[Double]] = []
        var ys: [Double] = []
        for _ in 0..<n {
            let x1 = Double.random(in: -1...1, using: &rng)
            let x2 = Double.random(in: -1...1, using: &rng)
            xs.append([x1, x2])
            ys.append(1.5 * x1 + 1.2 * x2 + Double.random(in: -0.05...0.05, using: &rng))
        }
        let grid = BICGrid.defaultGrid(high: 2.0, ratio: 1e-3, steps: 15)
        let selection = BICGrid.select(x: xs, y: ys, lambdas: grid)
        XCTAssertGreaterThan(abs(selection.result.coefficients[0]), 0.5)
        XCTAssertGreaterThan(abs(selection.result.coefficients[1]), 0.5)
    }
}
