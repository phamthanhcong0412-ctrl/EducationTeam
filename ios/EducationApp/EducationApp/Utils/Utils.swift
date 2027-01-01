import Foundation

class Utils {
    static func handleRelogin(completion: @escaping () -> Void) {
        completion()
    }
}

extension Notification.Name {
    static let didReceiveUnauthorized = Notification.Name("didReceiveUnauthorized")
    static let learningStoreDidChange = Notification.Name("learningStoreDidChange")
    static let learningThemeDidChange = Notification.Name("learningThemeDidChange")
    static let learningOnboardingDidComplete = Notification.Name("learningOnboardingDidComplete")
}
