import Foundation
import ThredPersistence

// MARK: — CheckIn ↔ CheckInEntity

extension CheckInEntity {
    convenience init(from value: CheckIn) {
        let dict = Dictionary(uniqueKeysWithValues: value.scores.map { ($0.key.rawValue, $0.value) })
        let data = (try? JSONEncoder().encode(dict)) ?? Data("{}".utf8)
        self.init(
            id: value.id,
            timestamp: value.timestamp,
            scoresJSON: data,
            lifeEventRaw: value.lifeEvent?.rawValue,
            journal: value.journal
        )
    }

    func toValue() -> CheckIn {
        let dict: [String: Double] = (try? JSONDecoder().decode([String: Double].self, from: scoresJSON)) ?? [:]
        let scores: [SymptomCode: Double] = Dictionary(uniqueKeysWithValues: dict.compactMap { (k, v) in
            SymptomCode(rawValue: k).map { ($0, v) }
        })
        let event = lifeEventRaw.flatMap(LifeEventTag.init(rawValue:))
        return CheckIn(
            id: id,
            timestamp: timestamp,
            scores: scores,
            lifeEvent: event,
            journal: journal
        )
    }
}

// MARK: — NetworkSnapshot ↔ NetworkSnapshotEntity

extension NetworkSnapshotEntity {
    /// Arbitrary stable UUID derived from the timestamp — SwiftData requires a unique id
    /// but NetworkSnapshot does not carry one in the value type.
    static func idFor(_ snapshot: NetworkSnapshot) -> UUID {
        // Use a v5-like deterministic id so regenerating the same snapshot upserts cleanly.
        let hash = "\(snapshot.estimatedAt.timeIntervalSince1970)-\(snapshot.window.duration)"
        return UUID(uuidString: "00000000-0000-4000-8000-\(String(format: "%012d", abs(hash.hashValue) % 1_000_000_000_000))")
            ?? UUID()
    }

    convenience init(from value: NetworkSnapshot) {
        let data = (try? JSONEncoder().encode(value)) ?? Data("{}".utf8)
        self.init(
            id: Self.idFor(value),
            estimatedAt: value.estimatedAt,
            windowStart: value.window.start,
            windowDuration: value.window.duration,
            payloadJSON: data
        )
    }

    func toValue() throws -> NetworkSnapshot {
        try JSONDecoder().decode(NetworkSnapshot.self, from: payloadJSON)
    }
}

// MARK: — ShareEvent ↔ ShareEventEntity

extension ShareEventEntity {
    convenience init(from value: ShareEvent) {
        self.init(
            id: value.id,
            createdAt: value.createdAt,
            recipientHint: value.recipientHint,
            expiresAt: value.expiresAt,
            includedItemsRaw: value.includedItems.map { $0.rawValue },
            encryptionKeyID: value.encryptionKeyID
        )
    }

    func toValue() -> ShareEvent {
        let items = includedItemsRaw.compactMap(ShareItem.init(rawValue:))
        return ShareEvent(
            id: id,
            createdAt: createdAt,
            recipientHint: recipientHint,
            expiresAt: expiresAt,
            includedItems: items,
            encryptionKeyID: encryptionKeyID
        )
    }
}
