import Foundation

public struct MLVarResult: Sendable, Equatable {
    /// p×p lag-1 coefficient matrix. `temporal[j][k]` is the effect of variable k
    /// at time t-1 on variable j at time t.
    public let temporal: [[Double]]
    /// p×p symmetric partial-correlation matrix computed from residual covariance.
    public let contemporaneous: [[Double]]

    public init(temporal: [[Double]], contemporaneous: [[Double]]) {
        self.temporal = temporal
        self.contemporaneous = contemporaneous
    }
}

public enum MLVar {

    /// Estimate a VAR(1) with lasso + contemporaneous partial-correlation network.
    /// Input `x` is raw observations [T][p]. Detrends + standardises internally.
    public static func estimate(_ x: [[Double]]) -> MLVarResult {
        let T = x.count
        guard let first = x.first else { return MLVarResult(temporal: [], contemporaneous: []) }
        let p = first.count
        precondition(T >= 10, "need at least 10 observations for meaningful estimation")

        let detrended = DataPrep.detrend(x)
        let z = DataPrep.standardise(detrended)

        let xLag = Array(z[0..<(T - 1)])
        let yMat = Array(z[1..<T])

        var temporal = Array(repeating: Array(repeating: 0.0, count: p), count: p)
        var residualMat: [[Double]] = Array(repeating: Array(repeating: 0.0, count: p), count: T - 1)

        for j in 0..<p {
            let y = yMat.map { $0[j] }
            let n = Double(xLag.count)
            var lambdaMax = 0.0
            for k in 0..<p {
                var dot = 0.0
                for i in 0..<xLag.count { dot += xLag[i][k] * y[i] }
                lambdaMax = max(lambdaMax, 2.0 * abs(dot) / n)
            }
            let grid = BICGrid.defaultGrid(high: max(lambdaMax, 1e-6), ratio: 1e-3, steps: 15)
            let selection = BICGrid.select(x: xLag, y: y, lambdas: grid)
            for k in 0..<p { temporal[j][k] = selection.result.coefficients[k] }
            for i in 0..<(T - 1) { residualMat[i][j] = selection.result.residuals[i] }
        }

        let cov = covariance(residualMat)
        let contemporaneous = PartialCorrelation.fromCovariance(cov)

        return MLVarResult(temporal: temporal, contemporaneous: contemporaneous)
    }

    static func covariance(_ m: [[Double]]) -> [[Double]] {
        let n = m.count
        guard let p = m.first?.count, n > 1 else { return [] }
        var means = Array(repeating: 0.0, count: p)
        for j in 0..<p {
            var s = 0.0
            for i in 0..<n { s += m[i][j] }
            means[j] = s / Double(n)
        }
        var cov = Array(repeating: Array(repeating: 0.0, count: p), count: p)
        for j in 0..<p {
            for k in j..<p {
                var s = 0.0
                for i in 0..<n { s += (m[i][j] - means[j]) * (m[i][k] - means[k]) }
                let v = s / Double(n - 1)
                cov[j][k] = v
                cov[k][j] = v
            }
        }
        // Ridge the diagonal slightly to guarantee invertibility when residuals are
        // near-collinear (can happen with p close to T).
        for j in 0..<p { cov[j][j] += 1e-6 }
        return cov
    }
}
