import UIKit
import UserNotifications

/// AppDelegate following SwiftBaseApp lifecycle architecture.
@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        configureServices()
        #if DEBUG
        verifyXIBBindings()
        #endif
        return true
    }

    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    private func configureServices() {
        _ = LearningStore.shared
    }

    #if DEBUG
    /// Verifies that every XIB screen loads its outlets cleanly on launch.
    private func verifyXIBBindings() {
        _ = OnboardingViewController(nibName: "OnboardingViewController", bundle: nil).view
        _ = HomeViewController(nibName: "HomeViewController", bundle: nil).view
        _ = ExploreViewController(nibName: "ExploreViewController", bundle: nil).view
        _ = LibraryViewController(nibName: "LibraryViewController", bundle: nil).view
        _ = ProfileViewController(nibName: "ProfileViewController", bundle: nil).view
        _ = JoinGroupViewController(nibName: "JoinGroupViewController", bundle: nil).view
        _ = ParentalGateViewController(nibName: "ParentalGateViewController", bundle: nil).view
        print("[XIB] EducationApp core screens verified OK")
    }
    #endif

    // MARK: - Deep link / Universal link

    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        handleDeepLink(url)
    }

    func application(_ application: UIApplication,
                     continue userActivity: NSUserActivity,
                     restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        if userActivity.activityType == NSUserActivityTypeBrowsingWeb,
           let url = userActivity.webpageURL {
            return handleUniversalLink(url)
        }
        return false
    }

    @discardableResult
    func handleDeepLink(_ url: URL) -> Bool {
        print("[Deeplink]", url)
        return true
    }

    @discardableResult
    func handleUniversalLink(_ url: URL) -> Bool {
        print("[UniversalLink]", url)
        return true
    }
}
