import UIKit

/// Base ViewController mirroring SwiftBaseApp.
/// Every screen uses a custom XIB-drawn navigation bar, so the system navigation bar is hidden.
open class BaseViewController: UIViewController {
    var dataModel = BaseDataModel()

    var statusBarType: UIStatusBarStyle = .default {
        didSet { setNeedsStatusBarAppearanceUpdate() }
    }

    open override var preferredStatusBarStyle: UIStatusBarStyle { statusBarType }

    private let statusBarExtraTopPadding: CGFloat = 16

    private var isIPhoneDuo: Bool {
        #if targetEnvironment(simulator)
        let identifier = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? ""
        #else
        var systemInfo = utsname()
        uname(&systemInfo)
        let identifier = Mirror(reflecting: systemInfo.machine).children.reduce(into: "") { result, element in
            guard let value = element.value as? Int8, value != 0 else { return }
            result.append(String(UnicodeScalar(UInt8(bitPattern: value))))
        }
        #endif
        return identifier == "iPhone19,4"
    }

    /// Status bar height for XIB-drawn navigation bars.
    var statusBarHeight: CGFloat {
        let window = view.window
        let managerHeight = window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
        let windowTopInset = window?.safeAreaInsets.top ?? 0
        let base = max(managerHeight, windowTopInset)
        let normalized = base > 0 ? base : 44
        let extraPadding: CGFloat = isIPhoneDuo ? statusBarExtraTopPadding : 0
        return normalized + extraPadding
    }

    open override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColor.shared.background
    }

    open override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }

    deinit {
        dataModel.removeAllRequest()
        NotificationCenter.default.removeObserver(self)
    }

    func showAlert(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
