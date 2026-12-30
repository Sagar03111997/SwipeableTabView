import Foundation

/// Bounds-safe selection and paging math, independent of UIKit.
struct TabSelection {
    let count: Int
    private(set) var index: Int?

    init(count: Int, initialIndex: Int = 0) {
        self.count = max(0, count)
        index = self.count == 0 ? nil : min(max(0, initialIndex), self.count - 1)
    }

    /// Returns whether the selection changed. Invalid indices are ignored.
    @discardableResult
    mutating func select(_ index: Int) -> Bool {
        guard (0..<count).contains(index), self.index != index else { return false }
        self.index = index
        return true
    }

    func nearestIndex(offset: Double, pageWidth: Double) -> Int? {
        guard count > 0, pageWidth > 0, pageWidth.isFinite, offset.isFinite else {
            return nil
        }
        let page = (offset / pageWidth).rounded()
        // Clamp before converting to Int to avoid overflow on extreme offsets.
        if page <= 0 { return 0 }
        if page >= Double(count - 1) { return count - 1 }
        return Int(page)
    }
}
