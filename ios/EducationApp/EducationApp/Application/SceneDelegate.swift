import UIKit

/// SceneDelegate following SwiftBaseApp pattern: manages Onboarding vs 4-Tab UITabBarController root.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        if let urlContext = connectionOptions.urlContexts.first {
            (UIApplication.shared.delegate as? AppDelegate)?.handleDeepLink(urlContext.url)
        }
        if let activity = connectionOptions.userActivities.first,
           activity.activityType == NSUserActivityTypeBrowsingWeb,
           let url = activity.webpageURL {
            (UIApplication.shared.delegate as? AppDelegate)?.handleUniversalLink(url)
        }

        let window = UIWindow(windowScene: windowScene)
        self.window = window
        applyThemePreference()
        routeRootViewController(animated: false)
        window.makeKeyAndVisible()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleThemeChanged),
            name: .learningThemeDidChange,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleOnboardingCompleted),
            name: .learningOnboardingDidComplete,
            object: nil
        )
    }

    @objc private func handleThemeChanged() {
        applyThemePreference()
    }

    @objc private func handleOnboardingCompleted() {
        routeRootViewController(animated: true)
    }

    func applyThemePreference() {
        switch LearningStore.shared.preferredColorSchemeRaw {
        case "light":
            window?.overrideUserInterfaceStyle = .light
        case "dark":
            window?.overrideUserInterfaceStyle = .dark
        default:
            window?.overrideUserInterfaceStyle = .unspecified
        }
    }

    func routeRootViewController(animated: Bool) {
        let rootVC: UIViewController
        if LearningStore.shared.hasCompletedOnboarding {
            rootVC = makeMainTabBarController()
        } else {
            let onboardingVC = OnboardingViewController(nibName: "OnboardingViewController", bundle: nil)
            rootVC = UINavigationController(rootViewController: onboardingVC)
        }

        guard animated, let window = window else {
            window?.rootViewController = rootVC
            return
        }
        UIView.transition(with: window, duration: 0.25, options: .transitionCrossDissolve) {
            window.rootViewController = rootVC
        }
    }

    private func makeMainTabBarController() -> UITabBarController {
        let homeVC = HomeViewController(nibName: "HomeViewController", bundle: nil)
        homeVC.tabBarItem = UITabBarItem(
            title: "Tab_Home".localize,
            image: UIImage(systemName: "house"),
            selectedImage: UIImage(systemName: "house.fill")
        )

        let exploreVC = ExploreViewController(nibName: "ExploreViewController", bundle: nil)
        exploreVC.tabBarItem = UITabBarItem(
            title: "Tab_Explore".localize,
            image: UIImage(systemName: "safari"),
            selectedImage: UIImage(systemName: "safari.fill")
        )

        let libraryVC = LibraryViewController(nibName: "LibraryViewController", bundle: nil)
        libraryVC.tabBarItem = UITabBarItem(
            title: "Tab_Library".localize,
            image: UIImage(systemName: "bookmark"),
            selectedImage: UIImage(systemName: "bookmark.fill")
        )

        let profileVC = ProfileViewController(nibName: "ProfileViewController", bundle: nil)
        profileVC.tabBarItem = UITabBarItem(
            title: "Tab_Profile".localize,
            image: UIImage(systemName: "person"),
            selectedImage: UIImage(systemName: "person.fill")
        )

        let tabBarController = UITabBarController()
        tabBarController.tabBar.tintColor = AppColor.shared.primary
        tabBarController.viewControllers = [
            UINavigationController(rootViewController: homeVC),
            UINavigationController(rootViewController: exploreVC),
            UINavigationController(rootViewController: libraryVC),
            UINavigationController(rootViewController: profileVC)
        ]
        return tabBarController
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else { return }
        (UIApplication.shared.delegate as? AppDelegate)?.handleDeepLink(url)
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        if userActivity.activityType == NSUserActivityTypeBrowsingWeb,
           let url = userActivity.webpageURL {
            (UIApplication.shared.delegate as? AppDelegate)?.handleUniversalLink(url)
        }
    }
}
