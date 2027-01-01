import Foundation

/// Builds standard HTTP headers for every API call matching SwiftBaseApp.
class HeaderService {
    func getHeader() -> [String: String] {
        var header = HeaderService.buildDictHeader()
        TokenAuthHandler().apply(to: &header)
        return header
    }

    func getHeaderNoSessionId() -> [String: String] {
        var header = HeaderService.buildDictHeader()
        header.removeValue(forKey: "x-sessionid")
        return header
    }

    static func buildDictHeader() -> [String: String] {
        var result: [String: String] = [:]
        result["AppVersion"] = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        result["DeviceOS"] = "IOS"
        result["Content-Type"] = "application/json; charset=utf-8"
        result["x-culture"] = CacheUtils.shared.language
        return result
    }
}
