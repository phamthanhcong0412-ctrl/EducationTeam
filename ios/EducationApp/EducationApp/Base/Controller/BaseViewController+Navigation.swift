import UIKit

/// Navigation helpers matching SwiftBaseApp conventions.
extension BaseViewController {
    func pushVC(_ vc: UIViewController, animated: Bool = true) {
        navigationController?.pushViewController(vc, animated: animated)
    }

    func presentVC(_ vc: UIViewController,
                   style: UIModalPresentationStyle = .fullScreen,
                   animated: Bool = true) {
        vc.modalPresentationStyle = style
        present(vc, animated: animated)
    }

    func popVC(animated: Bool = true) {
        navigationController?.popViewController(animated: animated)
    }

    func popToRoot(animated: Bool = true) {
        navigationController?.popToRootViewController(animated: animated)
    }
}
