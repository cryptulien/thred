import Foundation

public enum ShareItem: String, Codable, Sendable, CaseIterable, Hashable {
    case network
    case trends
    case journal
    case lifeEvents = "life_events"
    case medications
}

public struct ShareEvent: Codable, Sendable, Equatable, Identifiable {
    public let id: UUID
    public let createdAt: Date
    public let recipientHint: String
    public let expiresAt: Date
    public let includedItems: [ShareItem]
    public let encryptionKeyID: String

    public init(
        id: UUID = UUID(),
        createdAt: Date,
        recipientHint: String,
        expiresAt: Date,
        includedItems: [ShareItem],
        encryptionKeyID: String
    ) {
        self.id = id
        self.createdAt = createdAt
        self.recipientHint = recipientHint
        self.expiresAt = expiresAt
        self.includedItems = includedItems
        self.encryptionKeyID = encryptionKeyID
    }

    enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case recipientHint = "recipient_hint"
        case expiresAt = "expires_at"
        case includedItems = "included_items"
        case encryptionKeyID = "encryption_key_id"
    }
}
