import Foundation

/// Standard networking error matching SwiftBaseApp.
struct ServerError: Error, Equatable {
    var message: String?
    var errorCode: EResponseErrorType = .notDefine
    var subCode: Int?

    init(message: String? = nil,
         errorCode: EResponseErrorType = .notDefine,
         subCode: Int? = nil) {
        self.message = message
        self.errorCode = errorCode
        self.subCode = subCode
    }
}
