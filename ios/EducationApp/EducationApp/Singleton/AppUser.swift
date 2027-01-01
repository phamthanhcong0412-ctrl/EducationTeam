import Foundation
import Security

/// Singleton managing current user session matching SwiftBaseApp (with Keychain token storage).
class AppUser: NSObject {
    static let shared = AppUser()

    private let keychainService = "com.education.app.auth"
    private let tokenAccount = "sessionId"

    var sessionId: String? {
        get { readKeychainToken() ?? CacheUtils.shared.string(forKey: "sessionId") }
        set {
            if let token = newValue {
                saveKeychainToken(token)
            } else {
                clearKeychainToken()
            }
            CacheUtils.shared.set(newValue, forKey: "sessionId")
        }
    }

    var userName: String? {
        get { CacheUtils.shared.string(forKey: "userName") }
        set { CacheUtils.shared.set(newValue, forKey: "userName") }
    }

    func logout() {
        sessionId = nil
        userName = nil
    }

    private func saveKeychainToken(_ token: String) {
        guard let data = token.data(using: .utf8) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: tokenAccount
        ]
        SecItemDelete(query as CFDictionary)
        var attributes = query
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(attributes as CFDictionary, nil)
    }

    private func readKeychainToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: tokenAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func clearKeychainToken() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: tokenAccount
        ]
        SecItemDelete(query as CFDictionary)
    }
}
