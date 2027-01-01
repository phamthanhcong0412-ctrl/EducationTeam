import UIKit

final class HomeViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var greetingLabel: UILabel!
    @IBOutlet private weak var audioGuideButton: UIButton!
    @IBOutlet private weak var gradeCollectionView: UICollectionView!
    @IBOutlet private weak var tableView: UITableView!

    private enum HomeSection: Int, CaseIterable {
        case continueLearning = 0
        case primaryTeacher = 1
        case gradeLessons = 2
    }

    private var lessons: [Lesson] = []
    private let refreshControl = UIRefreshControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        observeStore()
        loadLessons()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshHeader()
        tableView.reloadData()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint.constant = statusBarHeight
    }

    private func setupUI() {
        statusBarView.backgroundColor = AppColor.shared.surface
        navBarView.backgroundColor = AppColor.shared.surface
        view.backgroundColor = AppColor.shared.background

        greetingLabel.textColor = AppColor.shared.textPrimary
        audioGuideButton.backgroundColor = AppColor.shared.accent.withAlphaComponent(0.35)
        audioGuideButton.setTitleColor(AppColor.shared.textPrimary, for: .normal)
        audioGuideButton.layer.cornerRadius = 14

        gradeCollectionView.backgroundColor = .clear
        gradeCollectionView.dataSource = self
        gradeCollectionView.delegate = self
        gradeCollectionView.registerNibCell(GradeChipCollectionViewCell.self)

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 132
        tableView.registerNibCell(TeacherCardTableViewCell.self)
        tableView.registerNibCell(LessonCardTableViewCell.self)

        refreshControl.addTarget(self, action: #selector(loadLessons), for: .valueChanged)
        tableView.refreshControl = refreshControl

        SpeechGuideService.shared.onStateChanged = { [weak self] speaking in
            self?.audioGuideButton.setTitle(speaking ? "Dừng đọc" : "Nghe hướng dẫn", for: .normal)
        }
        refreshHeader()
    }

    private func observeStore() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleStoreChanged),
            name: .learningStoreDidChange,
            object: nil
        )
    }

    @objc private func handleStoreChanged() {
        refreshHeader()
        gradeCollectionView.reloadData()
        loadLessons()
    }

    private func refreshHeader() {
        let store = LearningStore.shared
        let prefix = store.gradeBand == .early ? "Chào con yêu, " : "Chào con, "
        greetingLabel.text = prefix + store.profile.displayName
        audioGuideButton.isHidden = store.gradeBand != .early
    }

    @objc private func loadLessons() {
        let store = LearningStore.shared
        if store.simulationMode == .slow {
            showLoading("Common_Loading".localize)
        }
        LearningService.getLessons(
            filter: LessonFilter(gradeId: store.profile.gradeId),
            joinedGroupIds: store.joinedGroupIds,
            complete: { [weak self] items in
                guard let self = self else { return }
                self.hideLoading()
                self.refreshControl.endRefreshing()
                self.lessons = items
                self.tableView.reloadData()
            },
            error: { [weak self] error in
                guard let self = self else { return }
                self.hideLoading()
                self.refreshControl.endRefreshing()
                self.showToast(error.message ?? "Common_Error".localize)
            }
        )
    }

    @IBAction private func onAudioGuideTapped(_ sender: UIButton) {
        let store = LearningStore.shared
        SpeechGuideService.shared.toggleSpeak(
            text: "Chào \(store.profile.displayName). Hôm nay con hãy chọn một bài học cùng cô Lan nhé.",
            soundEnabled: store.soundEnabled
        )
    }

    // MARK: - UICollectionView (Grade Selector)

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        MockCatalog.grades.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueCell(GradeChipCollectionViewCell.self, for: indexPath)
        if let grade = MockCatalog.grades.itemAtIndex(index: indexPath.item) {
            cell.configure(title: grade.label, isSelectedGrade: grade.id == LearningStore.shared.profile.gradeId)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let grade = MockCatalog.grades.itemAtIndex(index: indexPath.item) else { return }
        LearningStore.shared.setGrade(grade.id)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: 84, height: 40)
    }

    // MARK: - UITableViewDataSource & Delegate

    func numberOfSections(in tableView: UITableView) -> Int {
        HomeSection.allCases.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard let sec = HomeSection(rawValue: section) else { return nil }
        switch sec {
        case .continueLearning:
            return LearningStore.shared.firstInProgressLesson != nil ? "Tiếp tục học" : nil
        case .primaryTeacher:
            return "Giáo viên chính"
        case .gradeLessons:
            return "Bài mới của cô (Lớp \(LearningStore.shared.profile.gradeId))"
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let sec = HomeSection(rawValue: section) else { return 0 }
        switch sec {
        case .continueLearning:
            return LearningStore.shared.firstInProgressLesson != nil ? 1 : 0
        case .primaryTeacher:
            return MockCatalog.teachers.first(where: \.isPrimary) != nil ? 1 : 0
        case .gradeLessons:
            return lessons.count
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let sec = HomeSection(rawValue: indexPath.section) else { return UITableViewCell() }
        let store = LearningStore.shared

        switch sec {
        case .continueLearning:
            let cell = tableView.dequeueCell(LessonCardTableViewCell.self, for: indexPath)
            if let lesson = store.firstInProgressLesson {
                cell.configure(
                    lesson: lesson,
                    progress: store.progressMap[lesson.id],
                    isSaved: store.savedLessonIds.contains(lesson.id),
                    gradeBand: store.gradeBand
                )
                cell.onToggleSave = { store.toggleSave(lessonId: lesson.id) }
            }
            return cell

        case .primaryTeacher:
            let cell = tableView.dequeueCell(TeacherCardTableViewCell.self, for: indexPath)
            if let teacher = MockCatalog.teachers.first(where: \.isPrimary) {
                cell.configure(teacher: teacher, isFollowed: store.followedTeacherIds.contains(teacher.id))
                cell.onToggleFollow = { store.toggleFollow(teacherId: teacher.id) }
                cell.onOpenProfile = { [weak self] in
                    let vc = TeacherProfileViewController(teacherId: teacher.id)
                    self?.pushVC(vc)
                }
            }
            return cell

        case .gradeLessons:
            let cell = tableView.dequeueCell(LessonCardTableViewCell.self, for: indexPath)
            if let lesson = lessons.itemAtIndex(index: indexPath.row) {
                cell.configure(
                    lesson: lesson,
                    progress: store.progressMap[lesson.id],
                    isSaved: store.savedLessonIds.contains(lesson.id),
                    gradeBand: store.gradeBand
                )
                cell.onToggleSave = { store.toggleSave(lessonId: lesson.id) }
            }
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let sec = HomeSection(rawValue: indexPath.section) else { return }
        switch sec {
        case .continueLearning:
            if let lesson = LearningStore.shared.firstInProgressLesson {
                pushVC(LessonDetailViewController(lessonId: lesson.id))
            }
        case .primaryTeacher:
            if let teacher = MockCatalog.teachers.first(where: \.isPrimary) {
                pushVC(TeacherProfileViewController(teacherId: teacher.id))
            }
        case .gradeLessons:
            if let lesson = lessons.itemAtIndex(index: indexPath.row) {
                pushVC(LessonDetailViewController(lessonId: lesson.id))
            }
        }
    }
}
