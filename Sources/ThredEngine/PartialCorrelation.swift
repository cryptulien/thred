import Foundation

public enum PartialCorrelation {

    /// Compute partial correlations from a p×p covariance matrix by inverting
    /// the precision matrix and normalising.
    /// Returns a symmetric p×p matrix with zeros on the diagonal.
    public static func fromCovariance(_ cov: [[Double]]) -> [[Double]] {
        let p = cov.count
        precondition(cov.allSatisfy { $0.count == p }, "covariance must be square")
        let precision = invert(cov)
        var partial = Array(repeating: Array(repeating: 0.0, count: p), count: p)
        for i in 0..<p {
            for j in 0..<p where i != j {
                let denom = (precision[i][i] * precision[j][j]).squareRoot()
                partial[i][j] = denom == 0 ? 0 : -precision[i][j] / denom
            }
        }
        return partial
    }

    /// Pure-Swift Gauss-Jordan inverse. p is small (≤ 16 in practice), so this is
    /// acceptable and keeps us free of LAPACK bridging quirks across SDKs.
    static func invert(_ m: [[Double]]) -> [[Double]] {
        let n = m.count
        var a: [[Double]] = m.map { row in
            var r = row
            r.append(contentsOf: Array(repeating: 0.0, count: n))
            return r
        }
        for i in 0..<n { a[i][n + i] = 1.0 }

        for col in 0..<n {
            var pivotRow = col
            for r in col..<n where abs(a[r][col]) > abs(a[pivotRow][col]) { pivotRow = r }
            a.swapAt(col, pivotRow)
            let pivot = a[col][col]
            precondition(abs(pivot) > 1e-14, "singular or near-singular matrix; cannot invert")
            for k in 0..<(2 * n) { a[col][k] /= pivot }
            for r in 0..<n where r != col {
                let factor = a[r][col]
                if factor == 0 { continue }
                for k in 0..<(2 * n) { a[r][k] -= factor * a[col][k] }
            }
        }
        return a.map { Array($0[n..<(2 * n)]) }
    }
}
