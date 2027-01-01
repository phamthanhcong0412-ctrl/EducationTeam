import Foundation

/// UserDefaults wrapper matching SwiftBaseApp.
class CacheUtils {
    static let shared = CacheUtils()
    private let defaults = UserDefaults.standard
    private let languageKey = "language"

    var language: String { defaults.string(forKey: languageKey) ?? ELanguage.vietnamese.rawValue }

    func setLanguage(_ code: String) { defaults.set(code, forKey: languageKey) }
    func set(_ value: Any?, forKey key: String) { defaults.set(value, forKey: key) }
    func string(forKey key: String) -> String? { defaults.string(forKey: key) }
    func data(forKey key: String) -> Data? { defaults.data(forKey: key) }

    func clearAll() {
        if let domain = Bundle.main.bundleIdentifier {
            defaults.removePersistentDomain(forName: domain)
        }
    }
}
