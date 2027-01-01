import Foundation

/// Injects session header into outgoing HTTP requests matching SwiftBaseApp.
struct TokenAuthHandler {
    func apply(to header: inout [String: String]) {
        if let sessionId = AppUser.shared.sessionId {
            header["x-sessionid"] = sessionId
        }
    }
}
