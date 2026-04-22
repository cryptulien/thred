import Foundation

public enum Bridges {

    /// MVP heuristic per PRD §5.5: top-`top` closeness nodes that connect to 3+ neighbours.
    public static func identify(_ adjacency: [[Double]], top: Int = 2) -> [Int] {
        let p = adjacency.count
        let closeness = Centrality.closeness(adjacency)
        let degreeFilter = (0..<p).filter { i in
            (0..<p).reduce(0) { acc, j in acc + (i != j && adjacency[i][j] != 0 ? 1 : 0) } >= 3
        }
        let ranked = degreeFilter.sorted { closeness[$0] > closeness[$1] }
        return Array(ranked.prefix(top))
    }
}
