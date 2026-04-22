import Foundation

public enum Centrality {

    public static func strength(_ adjacency: [[Double]]) -> [Double] {
        adjacency.enumerated().map { (i, row) in
            row.enumerated().reduce(0.0) { acc, pair in
                pair.offset == i ? acc : acc + abs(pair.element)
            }
        }
    }

    /// Closeness on a weighted graph where edge distance = 1 / |weight| when weight != 0.
    /// Returns 0 for isolated nodes.
    public static func closeness(_ adjacency: [[Double]]) -> [Double] {
        let p = adjacency.count
        var result = Array(repeating: 0.0, count: p)
        for source in 0..<p {
            let d = dijkstra(adjacency, from: source)
            let reachable = d.enumerated().filter { $0.offset != source && $0.element.isFinite }
            if reachable.isEmpty { result[source] = 0; continue }
            let sum = reachable.map { $0.element }.reduce(0, +)
            result[source] = sum == 0 ? 0 : Double(reachable.count) / sum
        }
        return result
    }

    /// Brandes' algorithm on the positive-weight skeleton (edge existence, unweighted BFS).
    public static func betweenness(_ adjacency: [[Double]]) -> [Double] {
        let p = adjacency.count
        var cb = Array(repeating: 0.0, count: p)
        let neighbours: [[Int]] = (0..<p).map { i in
            (0..<p).filter { j in j != i && adjacency[i][j] != 0 }
        }
        for s in 0..<p {
            var stack: [Int] = []
            var preds: [[Int]] = Array(repeating: [], count: p)
            var sigma = Array(repeating: 0.0, count: p); sigma[s] = 1
            var dist = Array(repeating: -1, count: p); dist[s] = 0
            var queue = [s]
            while !queue.isEmpty {
                let v = queue.removeFirst()
                stack.append(v)
                for w in neighbours[v] {
                    if dist[w] < 0 { dist[w] = dist[v] + 1; queue.append(w) }
                    if dist[w] == dist[v] + 1 { sigma[w] += sigma[v]; preds[w].append(v) }
                }
            }
            var delta = Array(repeating: 0.0, count: p)
            while let w = stack.popLast() {
                for v in preds[w] { delta[v] += (sigma[v] / sigma[w]) * (1 + delta[w]) }
                if w != s { cb[w] += delta[w] }
            }
        }
        let normaliser = Double((p - 1) * (p - 2))
        return normaliser > 0 ? cb.map { $0 / normaliser } : cb
    }

    private static func dijkstra(_ adj: [[Double]], from source: Int) -> [Double] {
        let p = adj.count
        var dist = Array(repeating: Double.infinity, count: p)
        var visited = Array(repeating: false, count: p)
        dist[source] = 0
        for _ in 0..<p {
            var u = -1
            var best = Double.infinity
            for v in 0..<p where !visited[v] && dist[v] < best { best = dist[v]; u = v }
            if u < 0 { break }
            visited[u] = true
            for v in 0..<p where !visited[v] && adj[u][v] != 0 {
                let step = 1.0 / abs(adj[u][v])
                if dist[u] + step < dist[v] { dist[v] = dist[u] + step }
            }
        }
        return dist
    }
}
