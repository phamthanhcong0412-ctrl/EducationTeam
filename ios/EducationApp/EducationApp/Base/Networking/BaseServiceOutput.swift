import Foundation
#if canImport(ObjectMapper)
import ObjectMapper

/// Standard backend response envelope: `{ success, code, message, data }`.
class BaseServiceOutput<T: Mappable>: Mappable {
    var success: Bool = false
    var code: Int = 0
    var message: String?
    var data: T?

    required init?(map: Map) {}

    func mapping(map: Map) {
        success <- map["success"]
        code    <- map["code"]
        message <- map["message"]
        data    <- map["data"]
    }
}
#else
struct BaseServiceOutput<T: Codable>: Codable {
    var success: Bool = false
    var code: Int = 0
    var message: String?
    var data: T?
}
#endif
