import UIKit

final class ExploreViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {
    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var filterButton: UIButton!
    @IBOutlet private weak var modeSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyLabel: UILabel!

    private var filter = LessonFilter()
    private var lessons: [Lesson] = []
    private var teachers: [Teacher] = MockCatalog.teachers

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(loadData),
            name: .learningStoreDidChange,
            object: nil
        )
        loadData()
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
        filterButton.tintColor = AppColor.shared.primary
        emptyLabel.textColor = AppColor.shared.textSecondary

        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal
        searchBar.placeholder = "Tìm bài giảng hoặc từ khóa..."

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 132
        tableView.keyboardDismissMode = .onDrag
        tableView.registerNibCell(LessonCardTableViewCell.self)
        tableView.registerNibCell(TeacherCardTableViewCell.self)
    }

    @objc private func loadData() {
        if modeSegmentedControl.selectedSegmentIndex == 0 {
            LearningService.getLessons(
                filter: filter,
                joinedGroupIds: LearningStore.shared.joinedGroupIds,
                complete: { [weak self] items in
                    guard let self = self else { return }
                    self.lessons = items
                    self.emptyLabel.isHidden = !items.isEmpty
                    self.emptyLabel.text = "Không có bài giảng phù hợp bộ lọc hiện tại."
                    self.tableView.reloadData()
                },
                error: { [weak self] error in
                    self?.showToast(error.message ?? "Common_Error".localize)
                }
            )
        } else {
            LearningService.getTeachers(
                complete: { [weak self] list in
                    guard let self = self else { return }
                    self.teachers = list
                    self.emptyLabel.isHidden = !list.isEmpty
                    self.tableView.reloadData()
                },
                error: { [weak self] error in
                    self?.showToast(error.message ?? "Common_Error".localize)
                }
            )
        }
    }

    @IBAction private func onModeChanged(_ sender: UISegmentedControl) {
        let isLessonTab = sender.selectedSegmentIndex == 0
        searchBar.isHidden = !isLessonTab
        filterButton.isHidden = !isLessonTab
        loadData()
    }

    @IBAction private func onFilterTapped(_ sender: UIButton) {
        let sheet = UIAlertController(title: "Lọc bài giảng", message: "Chọn nhanh theo môn học hoặc loại học liệu", preferredStyle: .actionSheet)
        sheet.addAction(UIAlertAction(title: "Tất cả bài giảng (Xóa bộ lọc)", style: .default) { [weak self] _ in
            self?.filter = LessonFilter(query: self?.filter.query ?? "")
            self?.loadData()
        })
        for subject in MockCatalog.subjects {
            sheet.addAction(UIAlertAction(title: "Môn \(subject.name)", style: .default) { [weak self] _ in
                self?.filter.subjectId = subject.id
                self?.loadData()
            })
        }
        sheet.addAction(UIAlertAction(title: "Chỉ hiện bài có Đề cương", style: .default) { [weak self] _ in
            self?.filter.requireOutline.toggle()
            self?.loadData()
        })
        sheet.addAction(UIAlertAction(title: "Chỉ hiện bài có PDF", style: .default) { [weak self] _ in
            self?.filter.requirePDF.toggle()
            self?.loadData()
        })
        sheet.addAction(UIAlertAction(title: "Common_Cancel".localize, style: .cancel))
        if let popover = sheet.popoverPresentationController {
            popover.sourceView = sender
            popover.sourceRect = sender.bounds
        }
        present(sheet, animated: true)
    }

    // MARK: - UISearchBarDelegate

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        filter.query = searchText
        loadData()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }

    // MARK: - UITableViewDataSource & Delegate

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        modeSegmentedControl.selectedSegmentIndex == 0 ? lessons.count : teachers.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let store = LearningStore.shared
        if modeSegmentedControl.selectedSegmentIndex == 0 {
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
        } else {
            let cell = tableView.dequeueCell(TeacherCardTableViewCell.self, for: indexPath)
            if let teacher = teachers.itemAtIndex(index: indexPath.row) {
                cell.configure(teacher: teacher, isFollowed: store.followedTeacherIds.contains(teacher.id))
                cell.onToggleFollow = { store.toggleFollow(teacherId: teacher.id) }
                cell.onOpenProfile = { [weak self] in
                    self?.pushVC(TeacherProfileViewController(teacherId: teacher.id))
                }
            }
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if modeSegmentedControl.selectedSegmentIndex == 0 {
            if let lesson = lessons.itemAtIndex(index: indexPath.row) {
                pushVC(LessonDetailViewController(lessonId: lesson.id))
            }
        } else if let teacher = teachers.itemAtIndex(index: indexPath.row) {
            pushVC(TeacherProfileViewController(teacherId: teacher.id))
        }
    }
}
