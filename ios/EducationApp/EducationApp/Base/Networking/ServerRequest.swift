import Foundation

enum HTTPMethod: String {
    case get = "GET", post = "POST", put = "PUT", delete = "DELETE"
}

/// Describes a single HTTP request matching SwiftBaseApp.
struct ServerRequest {
    let requestId = UUID().uuidString
    var url: String
    var httpMethod: HTTPMethod = .get
    var parameters: [String: Any]?
    var header: [String: String]?
    var timeOut: TimeInterval = 60

    init(url: String,
         httpMethod: HTTPMethod = .get,
         parameters: [String: Any]? = nil,
         header: [String: String]? = nil,
         timeOut: TimeInterval = 60) {
        self.url = url
        self.httpMethod = httpMethod
        self.parameters = parameters
        self.header = header
        self.timeOut = timeOut
    }
}
