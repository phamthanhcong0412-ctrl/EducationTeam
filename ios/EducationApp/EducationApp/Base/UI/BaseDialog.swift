import UIKit

/// Global alert dialog helper matching SwiftBaseApp.
enum BaseDialog {
    @discardableResult
    static func show(title: String? = nil,
                     message: String?,
                     confirmTitle: String = "OK",
                     cancelTitle: String? = nil,
                     onConfirm: (() -> Void)? = nil,
                     onCancel: (() -> Void)? = nil) -> UIAlertController? {
        guard let top = topViewController() else { return nil }
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        if let cancelTitle = cancelTitle {
            alert.addAction(UIAlertAction(title: cancelTitle, style: .cancel) { _ in onCancel?() })
        }
        alert.addAction(UIAlertAction(title: confirmTitle, style: .default) { _ in onConfirm?() })
        top.present(alert, animated: true)
        return alert
    }

    static func topViewController(base: UIViewController? = nil) -> UIViewController? {
        let base = base ?? UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }?.rootViewController
        if let nav = base as? UINavigationController { return topViewController(base: nav.visibleViewController) }
        if let tab = base as? UITabBarController, let selected = tab.selectedViewController {
            return topViewController(base: selected)
        }
        if let presented = base?.presentedViewController { return topViewController(base: presented) }
        return base
    }
}
