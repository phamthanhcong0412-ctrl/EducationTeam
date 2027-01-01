import UIKit

final class JoinGroupViewController: BaseFormViewController {
    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var helperLabel: UILabel!
    @IBOutlet private weak var codeTextField: UITextField!
    @IBOutlet private weak var checkCodeButton: UIButton!
    @IBOutlet private weak var previewCardView: UIView!
    @IBOutlet private weak var groupNameLabel: UILabel!
    @IBOutlet private weak var groupDescriptionLabel: UILabel!
    @IBOutlet private weak var confirmJoinButton: UIButton!
    @IBOutlet private weak var statusMessageLabel: UILabel!

    private var foundGroup: StudyGroup?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint.constant = statusBarHeight
    }

    private func setupUI() {
        statusBarView.backgroundColor = AppColor.shared.surface
        navBarView.backgroundColor = AppColor.shared.surface
        view.backgroundColor = AppColor.shared.background

        titleLabel.textColor = AppColor.shared.textPrimary
        helperLabel.textColor = AppColor.shared.textSecondary
        statusMessageLabel.textColor = AppColor.shared.textSecondary

        codeTextField.backgroundColor = AppColor.shared.surface
        codeTextField.layer.cornerRadius = 14
        codeTextField.layer.borderWidth = 1
        codeTextField.layer.borderColor = AppColor.shared.separator.cgColor
        codeTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
        codeTextField.leftViewMode = .always
        setupKeyboardToolbar(for: [codeTextField])

        checkCodeButton.backgroundColor = AppColor.shared.primary
        checkCodeButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)
        checkCodeButton.layer.cornerRadius = 14

        previewCardView.backgroundColor = AppColor.shared.surface
        previewCardView.layer.cornerRadius = 18
        previewCardView.layer.borderWidth = 1
        previewCardView.layer.borderColor = AppColor.shared.separator.cgColor
        previewCardView.isHidden = true

        groupNameLabel.textColor = AppColor.shared.textPrimary
        groupDescriptionLabel.textColor = AppColor.shared.textSecondary

        confirmJoinButton.backgroundColor = AppColor.shared.secondary
        confirmJoinButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)
        confirmJoinButton.layer.cornerRadius = 14
    }

    @IBAction private func onBackTapped(_ sender: UIButton) {
        popVC()
    }

    @IBAction private func onCheckCodeTapped(_ sender: UIButton) {
        dismissKeyboard()
        if let empty = firstEmptyField(among: [codeTextField]) {
            empty.becomeFirstResponder()
            showToast("Vui lòng nhập mã mời nhóm học.")
            return
        }
        let code = codeTextField.text ?? ""
        previewCardView.isHidden = true
        statusMessageLabel.text = ""

        LearningService.lookupStudyGroup(
            inviteCode: code,
            joinedGroupIds: LearningStore.shared.joinedGroupIds,
            complete: { [weak self] group in
                guard let self = self else { return }
                self.foundGroup = group
                self.groupNameLabel.text = group.name
                self.groupDescriptionLabel.text = "Lớp \(group.gradeId) · \(group.description)"
                self.previewCardView.isHidden = false
            },
            error: { [weak self] error in
                self?.foundGroup = nil
                self?.statusMessageLabel.textColor = AppColor.shared.danger
                self?.statusMessageLabel.text = error.message ?? "Common_Error".localize
            }
        )
    }

    @IBAction private func onConfirmJoinTapped(_ sender: UIButton) {
        guard let group = foundGroup else { return }
        LearningStore.shared.joinGroup(group.id)
        previewCardView.isHidden = true
        statusMessageLabel.textColor = AppColor.shared.secondary
        statusMessageLabel.text = "Đã tham gia \(group.name)! Nội dung riêng của nhóm đã hiển thị."
        showToast("Tham gia nhóm thành công!")
    }
}
