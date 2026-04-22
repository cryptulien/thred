import Foundation

public struct NetworkNode: Codable, Sendable, Equatable, Hashable {
    public let code: SymptomCode
    public let label: String

    public init(code: SymptomCode, label: String) {
        self.code = code
        self.label = label
    }
}

public struct NetworkEdge: Codable, Sendable, Equatable, Hashable {
    public let from: SymptomCode
    public let to: SymptomCode
    public let weight: Double
    public let lag: Int
    public let confidence: Double

    public init(from: SymptomCode, to: SymptomCode, weight: Double, lag: Int, confidence: Double) {
        self.from = from
        self.to = to
        self.weight = weight
        self.lag = lag
        self.confidence = confidence
    }
}

public struct NetworkSnapshot: Codable, Sendable, Equatable {
    public let estimatedAt: Date
    public let window: DateInterval
    public let nodes: [NetworkNode]
    public let edges: [NetworkEdge]
    public let centrality: [SymptomCode: Double]
    public let bridges: [SymptomCode]
    public let interpretation: String?

    public init(
        estimatedAt: Date,
        window: DateInterval,
        nodes: [NetworkNode],
        edges: [NetworkEdge],
        centrality: [SymptomCode: Double],
        bridges: [SymptomCode],
        interpretation: String?
    ) {
        self.estimatedAt = estimatedAt
        self.window = window
        self.nodes = nodes
        self.edges = edges
        self.centrality = centrality
        self.bridges = bridges
        self.interpretation = interpretation
    }

    enum CodingKeys: String, CodingKey {
        case estimatedAt = "estimated_at"
        case window
        case nodes
        case edges
        case centrality
        case bridges
        case interpretation
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(estimatedAt, forKey: .estimatedAt)
        try c.encode(window, forKey: .window)
        try c.encode(nodes, forKey: .nodes)
        try c.encode(edges, forKey: .edges)
        let centralityStringified = Dictionary(uniqueKeysWithValues: centrality.map { ($0.key.rawValue, $0.value) })
        try c.encode(centralityStringified, forKey: .centrality)
        try c.encode(bridges, forKey: .bridges)
        try c.encodeIfPresent(interpretation, forKey: .interpretation)
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let estimatedAt = try c.decode(Date.self, forKey: .estimatedAt)
        let window = try c.decode(DateInterval.self, forKey: .window)
        let nodes = try c.decode([NetworkNode].self, forKey: .nodes)
        let edges = try c.decode([NetworkEdge].self, forKey: .edges)
        let centralityStringified = try c.decode([String: Double].self, forKey: .centrality)
        let centrality: [SymptomCode: Double] = Dictionary(uniqueKeysWithValues: centralityStringified.compactMap { (k, v) in
            SymptomCode(rawValue: k).map { ($0, v) }
        })
        let bridges = try c.decode([SymptomCode].self, forKey: .bridges)
        let interpretation = try c.decodeIfPresent(String.self, forKey: .interpretation)
        self.init(
            estimatedAt: estimatedAt,
            window: window,
            nodes: nodes,
            edges: edges,
            centrality: centrality,
            bridges: bridges,
            interpretation: interpretation
        )
    }
}
