import XCTest
@testable import LiquorPOS

final class LiquorPOSTests: XCTestCase {
    func testMockInventoryHasData() {
        XCTAssertFalse(MockData.inventoryItems.isEmpty)
    }
}
