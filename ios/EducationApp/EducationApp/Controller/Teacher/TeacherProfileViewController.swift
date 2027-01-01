import UIKit

final class TeacherProfileViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var headerCardView: UIView!
    @IBOutlet private weak var teacherNameLabel: UILabel!
    @IBOutlet private weak var teacherTitleLabel: UILabel!
    @IBOutlet private weak var teacherBioLabel: UILabel!
    @IBOutlet private weak var followButton: UIButton!
    @IBOutlet private weak var tableView: UITableView!

    private let teacherId: String
    private var teacher: Teacher?
    private var courses: [Course] = []

    init(teacherId: String) {
        self.teacherId = teacherId
        super.init(nibName: "TeacherProfileViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.teacherId = "teacher-primary"
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadTeacher()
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
        headerCardView.backgroundColor = AppColor.shared.surface
        headerCardView.layer.cornerRadius = 20
        headerCardView.layer.borderWidth = 1
        headerCardView.layer.borderColor = AppColor.shared.separator.cgColor

        teacherNameLabel.textColor = AppColor.shared.textPrimary
        teacherTitleLabel.textColor = AppColor.shared.textSecondary
        teacherBioLabel.textColor = AppColor.shared.textPrimary
        followButton.layer.cornerRadius = 14

        tableView.backgroundColor = .clear
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 76
        tableView.registerCell(UITableViewCell.self)
    }

    private func loadTeacher() {
        teacher = MockCatalog.teachers.first(where: { $0.id == teacherId })
        courses = MockCatalog.courses.filter { $0.teacherId == teacherId }

        teacherNameLabel.text = teacher?.name ?? "Giáo viên"
        teacherTitleLabel.text = teacher?.title ?? ""
        teacherBioLabel.text = teacher?.bio ?? ""
        updateFollowButton()
        tableView.reloadData()
    }

    private func updateFollowButton() {
        let isFollowed = LearningStore.shared.followedTeacherIds.contains(teacherId)
        followButton.setTitle(isFollowed ? "Đang theo dõi (Bấm để bỏ)" : "Theo dõi giáo viên", for: .normal)
        followButton.backgroundColor = isFollowed ? AppColor.shared.secondary : AppColor.shared.primary
        followButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)
    }

    @IBAction private func onBackTapped(_ sender: UIButton) {
        popVC()
    }

    @IBAction private func onFollowTapped(_ sender: UIButton) {
        LearningStore.shared.toggleFollow(teacherId: teacherId)
        updateFollowButton()
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        "Các bộ bài giảng (\(courses.count))"
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        courses.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(UITableViewCell.self, for: indexPath)
        if let course = courses.itemAtIndex(index: indexPath.row) {
            var config = cell.defaultContentConfiguration()
            config.text = course.title
            config.secondaryText = "Lớp \(course.gradeId) · \(course.description)"
            config.textProperties.color = AppColor.shared.textPrimary
            config.secondaryTextProperties.color = AppColor.shared.textSecondary
            cell.contentConfiguration = config
            cell.backgroundColor = AppColor.shared.surface
            cell.accessoryType = .disclosureIndicator
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if let course = courses.itemAtIndex(index: indexPath.row) {
            pushVC(CourseDetailViewController(courseId: course.id))
        }
    }
}
