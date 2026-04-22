import XCTest
@testable import ThredPersistence

final class ItemCatalogTests: XCTestCase {

    func test_catalogHas16Items() {
        XCTAssertEqual(ItemCatalog.all.count, 16)
    }

    func test_everyItemCodeIsUniqueAndLookupWorks() {
        let codes = ItemCatalog.all.map(\.code)
        XCTAssertEqual(Set(codes).count, codes.count, "duplicate SymptomCode in catalog")
        for item in ItemCatalog.all {
            XCTAssertEqual(ItemCatalog.item(for: item.code)?.code, item.code)
        }
    }

    func test_everyItemHasNonEmptyPromptAndAnchors() {
        for item in ItemCatalog.all {
            XCTAssertFalse(item.promptText.isEmpty, "\(item.code): empty prompt")
            XCTAssertFalse(item.lowAnchor.isEmpty, "\(item.code): empty low anchor")
            XCTAssertFalse(item.highAnchor.isEmpty, "\(item.code): empty high anchor")
            XCTAssertFalse(item.label.isEmpty, "\(item.code): empty label")
        }
    }

    func test_labelsAreChipFriendly() {
        for item in ItemCatalog.all {
            XCTAssertLessThanOrEqual(item.label.count, 20, "\(item.code) label too long for chip: \(item.label)")
        }
    }

    func test_everyClusterHasAtLeastOneItem() {
        let covered = Set(ItemCatalog.all.map(\.cluster))
        for cluster in ClinicalItem.Cluster.allCases {
            XCTAssertTrue(covered.contains(cluster), "no item in cluster \(cluster)")
        }
    }

    func test_moodIsInCatalogAndAlwaysIncluded() {
        XCTAssertNotNil(ItemCatalog.item(for: ItemCatalog.alwaysIncluded))
        XCTAssertEqual(ItemCatalog.alwaysIncluded, .mood)
    }

    func test_defaultRotationItemsExistInCatalog() {
        for code in ItemCatalog.defaultRotation {
            XCTAssertNotNil(ItemCatalog.item(for: code), "default-rotation \(code) missing from catalog")
        }
        XCTAssertEqual(ItemCatalog.defaultRotation.count, 5)
        XCTAssertTrue(ItemCatalog.defaultRotation.contains(.mood))
    }
}
