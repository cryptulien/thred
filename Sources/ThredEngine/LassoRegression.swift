import Foundation

public struct LassoResult: Sendable, Equatable {
    public let intercept: Double
    public let coefficients: [Double]
    public let residuals: [Double]

    public init(intercept: Double, coefficients: [Double], residuals: [Double]) {
        self.intercept = intercept
        self.coefficients = coefficients
        self.residuals = residuals
    }
}

public enum LassoRegression {

    /// Fits `y = intercept + X β` under L1 penalty via cyclic coordinate descent
    /// with soft-thresholding. Inputs are NOT re-standardised; callers should run
    /// DataPrep.standardise first when that is semantically appropriate.
    public static func fit(
        x: [[Double]],
        y: [Double],
        lambda: Double,
        maxIterations: Int = 1000,
        tolerance: Double = 1e-6
    ) -> LassoResult {
        precondition(x.count == y.count, "x and y must have matching row counts")
        let n = x.count
        guard let p = x.first?.count else {
            return LassoResult(intercept: 0, coefficients: [], residuals: y)
        }
        precondition(n > 0 && p > 0)

        let yMean = y.reduce(0, +) / Double(n)
        let yC = y.map { $0 - yMean }
        var xMeans = Array(repeating: 0.0, count: p)
        for j in 0..<p {
            var s = 0.0
            for i in 0..<n { s += x[i][j] }
            xMeans[j] = s / Double(n)
        }
        var xC: [[Double]] = Array(repeating: Array(repeating: 0.0, count: p), count: n)
        for i in 0..<n {
            for j in 0..<p { xC[i][j] = x[i][j] - xMeans[j] }
        }

        var xSq = Array(repeating: 0.0, count: p)
        for j in 0..<p {
            var s = 0.0
            for i in 0..<n { s += xC[i][j] * xC[i][j] }
            xSq[j] = s
        }

        var beta = Array(repeating: 0.0, count: p)
        var residual = yC

        for _ in 0..<maxIterations {
            var maxChange = 0.0
            for j in 0..<p {
                if xSq[j] == 0 { continue }
                var rho = 0.0
                for i in 0..<n {
                    rho += xC[i][j] * (residual[i] + xC[i][j] * beta[j])
                }
                let threshold = lambda * Double(n) / 2.0
                let newBetaJ: Double
                if rho > threshold {
                    newBetaJ = (rho - threshold) / xSq[j]
                } else if rho < -threshold {
                    newBetaJ = (rho + threshold) / xSq[j]
                } else {
                    newBetaJ = 0
                }
                let delta = newBetaJ - beta[j]
                if delta != 0 {
                    for i in 0..<n { residual[i] -= xC[i][j] * delta }
                    beta[j] = newBetaJ
                    maxChange = max(maxChange, abs(delta))
                }
            }
            if maxChange < tolerance { break }
        }

        var intercept = yMean
        for j in 0..<p { intercept -= beta[j] * xMeans[j] }

        var fullResiduals = Array(repeating: 0.0, count: n)
        for i in 0..<n {
            var pred = intercept
            for j in 0..<p { pred += x[i][j] * beta[j] }
            fullResiduals[i] = y[i] - pred
        }

        return LassoResult(intercept: intercept, coefficients: beta, residuals: fullResiduals)
    }
}
