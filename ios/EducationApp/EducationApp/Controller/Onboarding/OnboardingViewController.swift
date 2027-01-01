import UIKit

final class OnboardingViewController: BaseFormViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var progressLabel: UILabel!
    @IBOutlet private weak var heroIconImageView: UIImageView!
    @IBOutlet private weak var headlineLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var gradeCollectionView: UICollectionView!
    @IBOutlet private weak var nameFieldContainer: UIView!
    @IBOutlet private weak var nameTextField: UITextField!
    @IBOutlet private weak var privacyNoteLabel: UILabel!
    @IBOutlet private weak var primaryActionButton: UIButton!
    @IBOutlet private weak var primaryButtonHeightConstraint: NSLayoutConstraint!

    private var step: Int = 0
    private var selectedGradeId: Int = 3

    private let introPages: [(title: String, subtitle: String, symbol: String)] = [
        ("Học nhẹ nhàng cùng cô giáo", "Tìm đúng bài theo lớp, môn và chương. Xem bài giảng và đọc đề cương gọn gàng.", "book.pages.fill"),
        ("Luyện tập thân thiện", "Không đếm ngược gây áp lực, có gợi ý của cô khi sai 2 lần liên tiếp.", "checkmark.seal.fill"),
        ("Khám phá không cần đăng nhập", "Học ngay các bài công khai và lưu tiến độ trên thiết bị. Không hỏi số điện thoại hay địa chỉ.", "hand.wave.fill")
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        renderStep()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint.constant = statusBarHeight
    }

    private func setupUI() {
        statusBarView.backgroundColor = AppColor.shared.background
        view.backgroundColor = AppColor.shared.background

        progressLabel.textColor = AppColor.shared.primary
        heroIconImageView.tintColor = AppColor.shared.primary
        headlineLabel.textColor = AppColor.shared.textPrimary
        descriptionLabel.textColor = AppColor.shared.textSecondary
        privacyNoteLabel.textColor = AppColor.shared.textSecondary

        gradeCollectionView.backgroundColor = .clear
        gradeCollectionView.dataSource = self
        gradeCollectionView.delegate = self
        gradeCollectionView.registerNibCell(GradeChipCollectionViewCell.self)

        nameFieldContainer.backgroundColor = AppColor.shared.surface
        nameFieldContainer.layer.cornerRadius = 16
        nameFieldContainer.layer.borderWidth = 1
        nameFieldContainer.layer.borderColor = AppColor.shared.separator.cgColor

        setupKeyboardToolbar(for: [nameTextField])

        primaryActionButton.backgroundColor = AppColor.shared.primary
        primaryActionButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)
        primaryActionButton.layer.cornerRadius = 16
    }

    private func renderStep() {
        let band = GradeBand.from(gradeId: selectedGradeId)
        primaryButtonHeightConstraint.constant = band.primaryButtonHeight

        if step < introPages.count {
            let page = introPages[step]
            progressLabel.text = "Bước \(step + 1) / 5"
            heroIconImageView.isHidden = false
            heroIconImageView.image = UIImage(systemName: page.symbol)
            headlineLabel.text = page.title
            descriptionLabel.text = page.subtitle
            gradeCollectionView.isHidden = true
            nameFieldContainer.isHidden = true
            privacyNoteLabel.isHidden = true
            primaryActionButton.setTitle(step == 2 ? "Chọn khối lớp" : "Tiếp tục", for: .normal)
        } else if step == 3 {
            progressLabel.text = "Bước 4 / 5"
            heroIconImageView.isHidden = true
            headlineLabel.text = "Con đang học lớp mấy?"
            descriptionLabel.text = "Con có thể đổi khối lớp bất cứ lúc nào trên Trang chủ mà không mất bài đã lưu."
            gradeCollectionView.isHidden = false
            nameFieldContainer.isHidden = true
            privacyNoteLabel.isHidden = true
            gradeCollectionView.reloadData()
            primaryActionButton.setTitle("Tiếp tục", for: .normal)
        } else {
            progressLabel.text = "Bước 5 / 5"
            heroIconImageView.isHidden = true
            headlineLabel.text = "Tên gọi thân mật (tùy chọn)"
            descriptionLabel.text = "Cô giáo sẽ dùng tên này để chào con mỗi khi mở ứng dụng."
            gradeCollectionView.isHidden = true
            nameFieldContainer.isHidden = false
            privacyNoteLabel.isHidden = false
            primaryActionButton.setTitle("Vào học ngay", for: .normal)
        }
    }

    @IBAction private func onPrimaryActionTapped(_ sender: UIButton) {
        if step < 4 {
            step += 1
            renderStep()
        } else {
            dismissKeyboard()
            LearningStore.shared.completeOnboarding(
                gradeId: selectedGradeId,
                displayName: nameTextField.text ?? "",
                avatarId: "owl",
                favoriteSubjectIds: ["math", "vietnamese"]
            )
        }
    }

    // MARK: - UICollectionViewDataSource & Delegate

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        MockCatalog.grades.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueCell(GradeChipCollectionViewCell.self, for: indexPath)
        if let grade = MockCatalog.grades.itemAtIndex(index: indexPath.item) {
            cell.configure(title: grade.label, isSelectedGrade: grade.id == selectedGradeId)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let grade = MockCatalog.grades.itemAtIndex(index: indexPath.item) else { return }
        selectedGradeId = grade.id
        collectionView.reloadData()
        renderStep()
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.bounds.width - 12) / 2
        return CGSize(width: max(120, width), height: 56)
    }
}
