import Foundation

extension String {
    var localize: String { NSLocalizedString(self, comment: "") }
}
