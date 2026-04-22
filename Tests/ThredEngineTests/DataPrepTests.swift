import XCTest
@testable import ThredEngine

final class DataPrepTests: XCTestCase {

    func test_detrendRemovesPerfectLinearTrend() {
        let x: [[Double]] = (0..<20).map { [Double($0)] }
        let detrended = DataPrep.detrend(x)
        for row in detrended {
            XCTAssertEqual(row[0], 0.0, accuracy: 1e-9)
        }
    }

    func test_standardiseZeroMeanUnitVariance() {
        var rng = SystemRandomNumberGenerator()
        let x: [[Double]] = (0..<10).map { _ in [Double.random(in: 0...10, using: &rng)] }
        let z = DataPrep.standardise(x)
        let col = z.map { $0[0] }
        let mean = col.reduce(0, +) / Double(col.count)
        let variance = col.map { pow($0 - mean, 2) }.reduce(0, +) / Double(col.count - 1)
        XCTAssertEqual(mean, 0.0, accuracy: 1e-9)
        XCTAssertEqual(variance, 1.0, accuracy: 1e-6)
    }

    func test_standardiseConstantColumnStaysZero() {
        let x: [[Double]] = Array(repeating: [3.0, 5.0], count: 10)
        let z = DataPrep.standardise(x)
        for row in z {
            XCTAssertEqual(row[0], 0.0, accuracy: 1e-12)
            XCTAssertEqual(row[1], 0.0, accuracy: 1e-12)
        }
    }

    func test_detrendPreservesIndependentColumns() {
        let T = 50
        let x: [[Double]] = (0..<T).map { t in
            [Double(t), sin(Double(t))] // one linear, one non-linear
        }
        let detrended = DataPrep.detrend(x)
        // linear column should be near zero after detrending
        for row in detrended { XCTAssertEqual(row[0], 0.0, accuracy: 1e-9) }
        // the sin column keeps its variability
        let col1 = detrended.map { $0[1] }
        let variance = col1.map { $0 * $0 }.reduce(0, +) / Double(T)
        XCTAssertGreaterThan(variance, 0.1)
    }
}
