import XCTest
@testable import SwipeableTabView

final class TabSelectionTests: XCTestCase {
    func testEmptySelection() {
        var selection = TabSelection(count: 0)
        XCTAssertNil(selection.index)
        XCTAssertFalse(selection.select(0))
        XCTAssertNil(selection.nearestIndex(offset: 0, pageWidth: 320))
    }

    func testInitialIndexClampsToBounds() {
        XCTAssertEqual(TabSelection(count: 3, initialIndex: -5).index, 0)
        XCTAssertEqual(TabSelection(count: 3, initialIndex: 20).index, 2)
        XCTAssertEqual(TabSelection(count: 3, initialIndex: 1).index, 1)
    }

    func testSelectionRejectsInvalidAndDuplicateIndices() {
        var selection = TabSelection(count: 3)
        XCTAssertFalse(selection.select(-1))
        XCTAssertFalse(selection.select(3))
        XCTAssertFalse(selection.select(0))
        XCTAssertTrue(selection.select(2))
        XCTAssertEqual(selection.index, 2)
        XCTAssertFalse(selection.select(2))
    }

    func testPagingRoundsAndClamps() {
        let selection = TabSelection(count: 3)
        XCTAssertEqual(selection.nearestIndex(offset: -40, pageWidth: 320), 0)
        XCTAssertEqual(selection.nearestIndex(offset: 159, pageWidth: 320), 0)
        XCTAssertEqual(selection.nearestIndex(offset: 160, pageWidth: 320), 1)
        XCTAssertEqual(selection.nearestIndex(offset: 640, pageWidth: 320), 2)
        XCTAssertEqual(selection.nearestIndex(offset: 10_000, pageWidth: 320), 2)
    }

    func testInvalidGeometry() {
        let selection = TabSelection(count: 3)
        XCTAssertNil(selection.nearestIndex(offset: 0, pageWidth: 0))
        XCTAssertNil(selection.nearestIndex(offset: .nan, pageWidth: 320))
        XCTAssertNil(selection.nearestIndex(offset: 0, pageWidth: .infinity))
        XCTAssertEqual(selection.nearestIndex(offset: .greatestFiniteMagnitude, pageWidth: 0.1), 2)
    }
}
