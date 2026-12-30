#if canImport(UIKit)
import UIKit
import XCTest
@testable import SwipeableTabView

final class SwipeableTabViewControllerTests: XCTestCase {
    @MainActor
    func testSelectionAndChildContainment() {
        let first = UIViewController()
        let second = UIViewController()
        let controller = SwipeableTabViewController(tabs: [
            .init("First", viewController: first),
            .init("Second", viewController: second)
        ])
        var changes: [Int] = []
        controller.onSelectionChanged = { changes.append($0) }
        XCTAssertTrue(controller.selectTab(at: 1, animated: false))
        controller.loadViewIfNeeded()
        controller.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
        controller.view.layoutIfNeeded()

        XCTAssertEqual(controller.selectedIndex, 1)
        XCTAssertTrue(first.parent === controller)
        XCTAssertTrue(second.parent === controller)
        XCTAssertTrue(first.view.accessibilityElementsHidden)
        XCTAssertFalse(second.view.accessibilityElementsHidden)
        XCTAssertTrue(controller.selectTab(at: 1, animated: false))
        XCTAssertFalse(controller.selectTab(at: 4, animated: false))
        XCTAssertEqual(changes, [1])
        XCTAssertTrue(controller.selectTab(at: 0, animated: false))
        XCTAssertEqual(changes, [1, 0])
        XCTAssertFalse(first.view.accessibilityElementsHidden)
        XCTAssertTrue(second.view.accessibilityElementsHidden)
    }

    @MainActor
    func testEmptyTabs() {
        let controller = SwipeableTabViewController(tabs: [])
        controller.loadViewIfNeeded()
        XCTAssertNil(controller.selectedIndex)
        XCTAssertFalse(controller.selectTab(at: 0))
    }
}
#endif
