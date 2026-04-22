import Foundation
import SwiftData
import ThredPersistence

@Model
final class CheckInEntity {
    /// Matches ThredPersistence.CheckIn.id (UUID).
    @Attribute(.unique) var id: UUID
    var timestamp: Date
    /// Serialised as `[String: Double]` where keys are SymptomCode.rawValue.
    /// SwiftData does not support `[SymptomCode: Double]` directly.
    var scoresJSON: Data
    var lifeEventRaw: String?
    var journal: String?

    init(id: UUID, timestamp: Date, scoresJSON: Data, lifeEventRaw: String?, journal: String?) {
        self.id = id
        self.timestamp = timestamp
        self.scoresJSON = scoresJSON
        self.lifeEventRaw = lifeEventRaw
        self.journal = journal
    }
}

@Model
final class NetworkSnapshotEntity {
    @Attribute(.unique) var id: UUID
    var estimatedAt: Date
    var windowStart: Date
    var windowDuration: TimeInterval
    /// Full snapshot serialised as Codable JSON — easier than mapping each edge.
    var payloadJSON: Data

    init(id: UUID, estimatedAt: Date, windowStart: Date, windowDuration: TimeInterval, payloadJSON: Data) {
        self.id = id
        self.estimatedAt = estimatedAt
        self.windowStart = windowStart
        self.windowDuration = windowDuration
        self.payloadJSON = payloadJSON
    }
}

@Model
final class ShareEventEntity {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var recipientHint: String
    var expiresAt: Date
    var includedItemsRaw: [String]
    var encryptionKeyID: String

    init(id: UUID, createdAt: Date, recipientHint: String, expiresAt: Date, includedItemsRaw: [String], encryptionKeyID: String) {
        self.id = id
        self.createdAt = createdAt
        self.recipientHint = recipientHint
        self.expiresAt = expiresAt
        self.includedItemsRaw = includedItemsRaw
        self.encryptionKeyID = encryptionKeyID
    }
}

/// Convenience for the app bootstrap.
enum ModelSchemaVersion {
    static var entities: [any PersistentModel.Type] {
        [CheckInEntity.self, NetworkSnapshotEntity.self, ShareEventEntity.self]
    }
}
