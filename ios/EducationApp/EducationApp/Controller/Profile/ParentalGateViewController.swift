import UIKit

final class ParentalGateViewController: BaseFormViewController {
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var challengeLabel: UILabel!
    @IBOutlet private weak var answerTextField: UITextField!
    @IBOutlet private weak var errorLabel: UILabel!
    @IBOutlet private weak var verifyButton: UIButton!
    @IBOutlet private weak var cancelButton: UIButton!

    var onVerified: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColor.shared.background
        titleLabel.textColor = AppColor.shared.textPrimary
        challengeLabel.textColor = AppColor.shared.primary
        errorLabel.textColor = AppColor.shared.danger
        errorLabel.isHidden = true

        answerTextField.backgroundColor = AppColor.shared.surface
        answerTextField.layer.cornerRadius = 14
        answerTextField.layer.borderWidth = 1
        answerTextField.layer.borderColor = AppColor.shared.separator.cgColor
        setupKeyboardToolbar(for: [answerTextField])

        verifyButton.backgroundColor = AppColor.shared.primary
        verifyButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)
        verifyButton.layer.cornerRadius = 14

        cancelButton.setTitleColor(AppColor.shared.textSecondary, for: .normal)
    }

    @IBAction private func onVerifyTapped(_ sender: UIButton) {
        let trimmed = (answerTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if Int(trimmed) == 42 {
            dismissKeyboard()
            dismiss(animated: true) { [weak self] in
                self?.onVerified?()
            }
        } else {
            errorLabel.isHidden = false
            errorLabel.text = "Kết quả chưa đúng, vui lòng thử lại."
        }
    }

    @IBAction private func onCancelTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }
}
