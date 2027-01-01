import UIKit

final class ProfileViewController: BaseViewController {
    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var profileCardView: UIView!
    @IBOutlet private weak var studentNameLabel: UILabel!
    @IBOutlet private weak var studentMetaLabel: UILabel!
    @IBOutlet private weak var changeGradeButton: UIButton!
    @IBOutlet private weak var joinGroupButton: UIButton!
    @IBOutlet private weak var joinedGroupsLabel: UILabel!
    @IBOutlet private weak var soundSwitch: UISwitch!
    @IBOutlet private weak var themeSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var demoAccountButton: UIButton!
    @IBOutlet private weak var parentGateButton: UIButton!
    @IBOutlet private weak var parentToolsContainerView: UIView!
    @IBOutlet private weak var networkSimulationSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var clearCacheButton: UIButton!

    private var isParentUnlocked: Bool = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshState),
            name: .learningStoreDidChange,
            object: nil
        )
        refreshState()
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
        profileCardView.backgroundColor = AppColor.shared.surface
        profileCardView.layer.cornerRadius = 20
        profileCardView.layer.borderWidth = 1
        profileCardView.layer.borderColor = AppColor.shared.separator.cgColor

        studentNameLabel.textColor = AppColor.shared.textPrimary
        studentMetaLabel.textColor = AppColor.shared.textSecondary
        joinedGroupsLabel.textColor = AppColor.shared.textSecondary

        [changeGradeButton, joinGroupButton, demoAccountButton, parentGateButton, clearCacheButton].forEach { button in
            button?.layer.cornerRadius = 14
        }
        changeGradeButton.backgroundColor = AppColor.shared.background
        changeGradeButton.setTitleColor(AppColor.shared.primary, for: .normal)

        joinGroupButton.backgroundColor = AppColor.shared.primary
        joinGroupButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)

        demoAccountButton.backgroundColor = AppColor.shared.secondary
        demoAccountButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)

        parentGateButton.backgroundColor = AppColor.shared.surface
        parentGateButton.setTitleColor(AppColor.shared.textPrimary, for: .normal)
        parentGateButton.layer.borderWidth = 1
        parentGateButton.layer.borderColor = AppColor.shared.separator.cgColor

        parentToolsContainerView.backgroundColor = AppColor.shared.surface
        parentToolsContainerView.layer.cornerRadius = 16
        clearCacheButton.backgroundColor = AppColor.shared.background
        clearCacheButton.setTitleColor(AppColor.shared.danger, for: .normal)
    }

    @objc private func refreshState() {
        let store = LearningStore.shared
        studentNameLabel.text = store.profile.displayName
        let roleText = store.profile.role == .student ? "Học sinh (Demo)" : "Chế độ khách"
        studentMetaLabel.text = "Lớp \(store.profile.gradeId) · \(roleText)"

        let groups = MockCatalog.studyGroups.filter { store.joinedGroupIds.contains($0.id) }
        joinedGroupsLabel.text = groups.isEmpty
            ? "Chưa tham gia nhóm học riêng nào."
            : "Đã tham gia: " + groups.map(\.name).joined(separator: ", ")

        soundSwitch.isOn = store.soundEnabled
        switch store.preferredColorSchemeRaw {
        case "light": themeSegmentedControl.selectedSegmentIndex = 1
        case "dark":  themeSegmentedControl.selectedSegmentIndex = 2
        default:      themeSegmentedControl.selectedSegmentIndex = 0
        }

        if store.profile.role == .student {
            demoAccountButton.setTitle("Đăng xuất về chế độ khách", for: .normal)
            demoAccountButton.backgroundColor = AppColor.shared.danger
        } else {
            demoAccountButton.setTitle("Đăng nhập demo & Hợp nhất tiến độ", for: .normal)
            demoAccountButton.backgroundColor = AppColor.shared.secondary
        }

        parentToolsContainerView.isHidden = !isParentUnlocked
        parentGateButton.setTitle(
            isParentUnlocked ? "Khóa khu vực phụ huynh" : "Mở khóa mục phụ huynh (Xác nhận người lớn)",
            for: .normal
        )

        if let index = NetworkSimulationMode.allCases.firstIndex(of: store.simulationMode) {
            networkSimulationSegmentedControl.selectedSegmentIndex = index
        }
    }

    @IBAction private func onChangeGradeTapped(_ sender: UIButton) {
        let sheet = UIAlertController(title: "Chọn khối lớp", message: "Bài đã lưu và tiến độ sẽ được giữ nguyên", preferredStyle: .actionSheet)
        for grade in MockCatalog.grades {
            sheet.addAction(UIAlertAction(title: "\(grade.label) — \(grade.subtitle)", style: .default) { _ in
                LearningStore.shared.setGrade(grade.id)
            })
        }
        sheet.addAction(UIAlertAction(title: "Common_Cancel".localize, style: .cancel))
        if let popover = sheet.popoverPresentationController {
            popover.sourceView = sender
            popover.sourceRect = sender.bounds
        }
        present(sheet, animated: true)
    }

    @IBAction private func onJoinGroupTapped(_ sender: UIButton) {
        let vc = JoinGroupViewController(nibName: "JoinGroupViewController", bundle: nil)
        pushVC(vc)
    }

    @IBAction private func onSoundSwitchChanged(_ sender: UISwitch) {
        LearningStore.shared.setSoundEnabled(sender.isOn)
    }

    @IBAction private func onThemeChanged(_ sender: UISegmentedControl) {
        let values = ["system", "light", "dark"]
        LearningStore.shared.setPreferredColorSchemeRaw(values.itemAtIndex(index: sender.selectedSegmentIndex) ?? "system")
    }

    @IBAction private func onDemoAccountTapped(_ sender: UIButton) {
        let store = LearningStore.shared
        if store.profile.role == .student {
            store.signOutToGuest()
            showToast("Đã chuyển về chế độ khách.")
        } else {
            let count = store.signInDemoStudent(email: "student.demo@education-app.example.com")
            showToast("Đã hợp nhất tiến độ (\(count) bài) an toàn.")
        }
    }

    @IBAction private func onParentGateTapped(_ sender: UIButton) {
        if isParentUnlocked {
            isParentUnlocked = false
            refreshState()
            return
        }
        let gateVC = ParentalGateViewController(nibName: "ParentalGateViewController", bundle: nil)
        gateVC.onVerified = { [weak self] in
            self?.isParentUnlocked = true
            self?.refreshState()
        }
        presentVC(gateVC, style: .pageSheet)
    }

    @IBAction private func onNetworkSimulationChanged(_ sender: UISegmentedControl) {
        if let mode = NetworkSimulationMode.allCases.itemAtIndex(index: sender.selectedSegmentIndex) {
            LearningStore.shared.simulationMode = mode
            showToast("Chế độ mạng QA: \(mode.rawValue)")
        }
    }

    @IBAction private func onClearCacheTapped(_ sender: UIButton) {
        CacheManager.shared.clearCache { [weak self] in
            self?.showToast("Đã xóa bộ nhớ đệm ảnh và tệp tạm.")
        }
    }
}
