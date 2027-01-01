import UIKit

final class CourseDetailViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var headerCardView: UIView!
    @IBOutlet private weak var courseGradeLabel: UILabel!
    @IBOutlet private weak var courseTitleLabel: UILabel!
    @IBOutlet private weak var courseDescriptionLabel: UILabel!
    @IBOutlet private weak var progressLabel: UILabel!
    @IBOutlet private weak var progressBar: UIProgressView!
    @IBOutlet private weak var tableView: UITableView!

    private let courseId: String
    private var chapters: [Chapter] = []
    private var chapterLessonsMap: [String: [Lesson]] = [:]

    init(courseId: String) {
        self.courseId = courseId
        super.init(nibName: "CourseDetailViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.courseId = "course-g3-math"
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        reloadCourse()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadCourse()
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

        courseGradeLabel.textColor = AppColor.shared.primary
        courseTitleLabel.textColor = AppColor.shared.textPrimary
        courseDescriptionLabel.textColor = AppColor.shared.textSecondary
        progressLabel.textColor = AppColor.shared.textSecondary
        progressBar.progressTintColor = AppColor.shared.primary
        progressBar.trackTintColor = AppColor.shared.separator

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 128
        tableView.registerNibCell(LessonCardTableViewCell.self)
    }

    private func reloadCourse() {
        let store = LearningStore.shared
        guard let course = MockCatalog.courses.first(where: { $0.id == courseId }) else { return }

        let allChapters = MockCatalog.chapters.filter { $0.courseId == course.id }.sorted { $0.order < $1.order }
        let accessible = MockCatalog.lessons.filter {
            $0.courseId == course.id && AccessControl.isAccessible($0, joinedGroupIds: store.joinedGroupIds)
        }

        var map: [String: [Lesson]] = [:]
        var nonEmptyChapters: [Chapter] = []
        for chapter in allChapters {
            let list = accessible.filter { $0.chapterId == chapter.id }
            if !list.isEmpty {
                map[chapter.id] = list
                nonEmptyChapters.append(chapter)
            }
        }
        chapters = nonEmptyChapters
        chapterLessonsMap = map

        let completedCount = accessible.filter { store.progressMap[$0.id]?.isCompleted == true }.count
        let ratio = accessible.isEmpty ? 0 : Float(completedCount) / Float(accessible.count)

        courseGradeLabel.text = "Lớp \(course.gradeId)"
        courseTitleLabel.text = course.title
        courseDescriptionLabel.text = course.description
        progressLabel.text = "Tiến độ: \(completedCount)/\(accessible.count) bài (\(Int(ratio * 100))%)"
        progressBar.progress = ratio
        progressBar.progressTintColor = (ratio == 1 && !accessible.isEmpty) ? AppColor.shared.secondary : AppColor.shared.primary
        tableView.reloadData()
    }

    @IBAction private func onBackTapped(_ sender: UIButton) {
        popVC()
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        chapters.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        chapters.itemAtIndex(index: section)?.title
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let chapter = chapters.itemAtIndex(index: section) else { return 0 }
        return chapterLessonsMap[chapter.id]?.count ?? 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(LessonCardTableViewCell.self, for: indexPath)
        let store = LearningStore.shared
        if let chapter = chapters.itemAtIndex(index: indexPath.section),
           let lesson = chapterLessonsMap[chapter.id]?.itemAtIndex(index: indexPath.row) {
            cell.configure(
                lesson: lesson,
                progress: store.progressMap[lesson.id],
                isSaved: store.savedLessonIds.contains(lesson.id),
                gradeBand: store.gradeBand
            )
            cell.onToggleSave = { [weak self] in
                store.toggleSave(lessonId: lesson.id)
                self?.tableView.reloadData()
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let chapter = chapters.itemAtIndex(index: indexPath.section),
           let lesson = chapterLessonsMap[chapter.id]?.itemAtIndex(index: indexPath.row) {
            pushVC(LessonDetailViewController(lessonId: lesson.id))
        }
    }
}
