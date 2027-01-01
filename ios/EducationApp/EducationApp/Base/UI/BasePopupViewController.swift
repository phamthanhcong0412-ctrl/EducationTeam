import UIKit

/// Full-screen blurred popup drawn with XIB matching SwiftBaseApp API.
open class BasePopupViewController: BaseViewController {
    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var contentLabel: UILabel!
    @IBOutlet private weak var cancelButton: UIButton!
    @IBOutlet private weak var confirmButton: UIButton!

    public var popupTitle: String?
    public var popupContent: String?
    public var confirmTitle: String = "Đồng ý"
    public var cancelTitle: String? = "Huỷ"
    public var onConfirm: (() -> Void)?
    public var onCancel: (() -> Void)?

    @discardableResult
    public static func show(from presenter: UIViewController,
                            title: String?,
                            content: String?,
                            confirmTitle: String = "Đồng ý",
                            cancelTitle: String? = "Huỷ",
                            onConfirm: (() -> Void)? = nil,
                            onCancel: (() -> Void)? = nil) -> BasePopupViewController {
        let vc = BasePopupViewController(nibName: "BasePopupViewController", bundle: nil)
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        vc.popupTitle = title
        vc.popupContent = content
        vc.confirmTitle = confirmTitle
        vc.cancelTitle = cancelTitle
        vc.onConfirm = onConfirm
        vc.onCancel = onCancel
        presenter.present(vc, animated: true)
        return vc
    }

    open override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        cardView.backgroundColor = AppColor.shared.surface
        cardView.layer.cornerRadius = 20

        titleLabel.text = popupTitle
        titleLabel.textColor = AppColor.shared.textPrimary
        titleLabel.isHidden = (popupTitle?.isEmpty ?? true)

        contentLabel.text = popupContent
        contentLabel.textColor = AppColor.shared.textSecondary

        confirmButton.setTitle(confirmTitle, for: .normal)
        confirmButton.backgroundColor = AppColor.shared.primary
        confirmButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)
        confirmButton.layer.cornerRadius = 14

        if let cancelTitle = cancelTitle, !cancelTitle.isEmpty {
            cancelButton.setTitle(cancelTitle, for: .normal)
            cancelButton.backgroundColor = AppColor.shared.background
            cancelButton.setTitleColor(AppColor.shared.textPrimary, for: .normal)
            cancelButton.layer.cornerRadius = 14
            cancelButton.isHidden = false
        } else {
            cancelButton.isHidden = true
        }
    }

    @IBAction private func onConfirmTapped(_ sender: UIButton) {
        dismiss(animated: true) { [weak self] in self?.onConfirm?() }
    }

    @IBAction private func onCancelTapped(_ sender: UIButton) {
        dismiss(animated: true) { [weak self] in self?.onCancel?() }
    }
}
