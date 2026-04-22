import Foundation

public enum DataPrep {

    /// Remove linear trend and column mean from each column.
    /// Input: matrix in [T][p] (rows of time-points).
    public static func detrend(_ x: [[Double]]) -> [[Double]] {
        guard let first = x.first else { return x }
        let T = x.count
        let p = first.count
        var out: [[Double]] = Array(repeating: Array(repeating: 0.0, count: p), count: T)
        let tValues = (0..<T).map { Double($0) }
        let tMean = tValues.reduce(0, +) / Double(T)
        let tCentered = tValues.map { $0 - tMean }
        let denom = tCentered.map { $0 * $0 }.reduce(0, +)

        for j in 0..<p {
            let column = x.map { $0[j] }
            let yMean = column.reduce(0, +) / Double(T)
            let yCentered = column.map { $0 - yMean }
            let slope = denom == 0
                ? 0
                : zip(tCentered, yCentered).map(*).reduce(0, +) / denom
            let intercept = yMean - slope * tMean
            for t in 0..<T {
                out[t][j] = column[t] - (intercept + slope * Double(t))
            }
        }
        return out
    }

    /// Column-wise z-score (sample variance). Constant columns → zero.
    public static func standardise(_ x: [[Double]]) -> [[Double]] {
        guard let first = x.first else { return x }
        let T = x.count
        let p = first.count
        var out: [[Double]] = Array(repeating: Array(repeating: 0.0, count: p), count: T)
        for j in 0..<p {
            let column = x.map { $0[j] }
            let mean = column.reduce(0, +) / Double(T)
            let sqDev = column.map { pow($0 - mean, 2) }.reduce(0, +)
            let std = T > 1 ? (sqDev / Double(T - 1)).squareRoot() : 0
            if std == 0 {
                for t in 0..<T { out[t][j] = 0 }
            } else {
                for t in 0..<T { out[t][j] = (column[t] - mean) / std }
            }
        }
        return out
    }
}
