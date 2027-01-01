import Foundation

extension Array {
    /// Safe element lookup by index (returns nil when out of bounds).
    func itemAtIndex(index: Int) -> Element? {
        guard index >= 0, index < count else { return nil }
        return self[index]
    }
}
