import Foundation

public enum LifeEventTag: String, Codable, Sendable, Hashable, CaseIterable {
    case work
    case sleep
    case family
    case health
    case none = "nothing_notable"
}

public struct CheckIn: Codable, Sendable, Equatable, Identifiable {
    public let id: UUID
    public let timestamp: Date
    public let scores: [SymptomCode: Double]
    public let lifeEvent: LifeEventTag?
    public let journal: String?

    public init(
        id: UUID = UUID(),
        timestamp: Date,
        scores: [SymptomCode: Double],
        lifeEvent: LifeEventTag?,
        journal: String?
    ) {
        self.id = id
        self.timestamp = timestamp
        self.scores = scores.mapValues { max(0.0, min(10.0, $0)) }
        self.lifeEvent = lifeEvent
        self.journal = journal
    }

    enum CodingKeys: String, CodingKey {
        case id
        case timestamp
        case scores
        case lifeEvent = "life_event"
        case journal
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(timestamp, forKey: .timestamp)
        let stringified = Dictionary(uniqueKeysWithValues: scores.map { ($0.key.rawValue, $0.value) })
        try container.encode(stringified, forKey: .scores)
        try container.encodeIfPresent(lifeEvent, forKey: .lifeEvent)
        try container.encodeIfPresent(journal, forKey: .journal)
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let id = try c.decode(UUID.self, forKey: .id)
        let timestamp = try c.decode(Date.self, forKey: .timestamp)
        let stringified = try c.decode([String: Double].self, forKey: .scores)
        let scores: [SymptomCode: Double] = Dictionary(uniqueKeysWithValues: stringified.compactMap { (k, v) in
            SymptomCode(rawValue: k).map { ($0, v) }
        })
        let lifeEvent = try c.decodeIfPresent(LifeEventTag.self, forKey: .lifeEvent)
        let journal = try c.decodeIfPresent(String.self, forKey: .journal)
        self.init(id: id, timestamp: timestamp, scores: scores, lifeEvent: lifeEvent, journal: journal)
    }
}
