import Foundation
#if canImport(ObjectMapper)
import ObjectMapper

/// Every entity conforms to BaseEntity (Mappable + Codable for CocoaPods & standalone builds).
protocol BaseEntity: Mappable, Codable {}
#else
protocol BaseEntity: Codable {}
#endif
