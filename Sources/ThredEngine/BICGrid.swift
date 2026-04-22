import Foundation

public enum BICGrid {

    public struct Selection: Equatable, Sendable {
        public let lambda: Double
        public let result: LassoResult
        public let bic: Double

        public init(lambda: Double, result: LassoResult, bic: Double) {
            self.lambda = lambda
            self.result = result
            self.bic = bic
        }
    }

    /// Select λ by minimising BIC = n·log(RSS/n) + k·log(n) where k is the count of
    /// non-zero coefficients.
    public static func select(
        x: [[Double]],
        y: [Double],
        lambdas: [Double]
    ) -> Selection {
        precondition(!lambdas.isEmpty)
        let n = Double(y.count)
        var best: Selection?
        for lambda in lambdas {
            let fit = LassoRegression.fit(x: x, y: y, lambda: lambda)
            let rss = fit.residuals.map { $0 * $0 }.reduce(0, +)
            let k = Double(fit.coefficients.filter { $0 != 0 }.count)
            let bic = n * log(max(rss, 1e-12) / n) + k * log(n)
            if best == nil || bic < best!.bic {
                best = Selection(lambda: lambda, result: fit, bic: bic)
            }
        }
        return best!
    }

    /// Log-spaced λ grid from `high` down to `high * ratio` with `steps` values.
    public static func defaultGrid(high: Double, ratio: Double = 1e-4, steps: Int = 20) -> [Double] {
        precondition(steps >= 2 && ratio > 0 && ratio < 1)
        let logHigh = log(high)
        let logLow = log(high * ratio)
        let step = (logHigh - logLow) / Double(steps - 1)
        return (0..<steps).map { exp(logHigh - Double($0) * step) }
    }
}
