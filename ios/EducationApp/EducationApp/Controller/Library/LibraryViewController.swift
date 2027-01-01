import UIKit

final class LibraryViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var categorySegmentedControl: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyLabel: UILabel!

    private var displayedLessons: [Lesson] = []
    private var downloadedDocIds: [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reloadLibrary),
            name: .learningStoreDidChange,
            object: nil
        )
        reloadLibrary()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadLibrary()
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
        emptyLabel.textColor = AppColor.shared.textSecondary

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 132
        tableView.registerNibCell(LessonCardTableViewCell.self)
        tableView.registerCell(UITableViewCell.self)
    }

    @IBAction private func onCategoryChanged(_ sender: UISegmentedControl) {
        reloadLibrary()
    }

    @objc private func reloadLibrary() {
        let store = LearningStore.shared
        switch categorySegmentedControl.selectedSegmentIndex {
        case 0: // Saved
            displayedLessons = store.savedLessonIds.compactMap { id in
                MockCatalog.lessons.first(where: { $0.id == id })
            }
            emptyLabel.text = "Chưa có bài đã lưu. Bấm biểu tượng Lưu ở bài học để xem lại nhanh tại đây."
            emptyLabel.isHidden = !displayedLessons.isEmpty
        case 1: // In Progress
            displayedLessons = MockCatalog.lessons.filter { store.progressMap[$0.id]?.state == .inProgress }
            emptyLabel.text = "Chưa có bài đang học."
            emptyLabel.isHidden = !displayedLessons.isEmpty
        case 2: // Completed
            displayedLessons = MockCatalog.lessons.filter { store.progressMap[$0.id]?.state == .completed }
            emptyLabel.text = "Chưa có bài hoàn thành."
            emptyLabel.isHidden = !displayedLessons.isEmpty
        default: // Offline PDFs
            downloadedDocIds = Array(store.downloadedDocumentIds).sorted()
            emptyLabel.text = "Chưa có tài liệu PDF tải về đọc offline."
            emptyLabel.isHidden = !downloadedDocIds.isEmpty
        }
        tableView.reloadData()
    }

    // MARK: - UITableViewDataSource & Delegate

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        categorySegmentedControl.selectedSegmentIndex == 3 ? downloadedDocIds.count : displayedLessons.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let store = LearningStore.shared
        if categorySegmentedControl.selectedSegmentIndex == 3 {
            let cell = tableView.dequeueCell(UITableViewCell.self, for: indexPath)
            let docId = downloadedDocIds.itemAtIndex(index: indexPath.row) ?? ""
            cell.backgroundColor = AppColor.shared.surface
            cell.textLabel?.text = "Tài liệu offline: \(docId).pdf"
            cell.textLabel?.textColor = AppColor.shared.textPrimary
            cell.imageView?.image = UIImage(systemName: "doc.richtext.fill")
            cell.imageView?.tintColor = AppColor.shared.primary
            cell.accessoryType = .disclosureIndicator
            return cell
        }

        let cell = tableView.dequeueCell(LessonCardTableViewCell.self, for: indexPath)
        if let lesson = displayedLessons.itemAtIndex(index: indexPath.row) {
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

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if categorySegmentedControl.selectedSegmentIndex == 3 {
            guard let docId = downloadedDocIds.itemAtIndex(index: indexPath.row) else { return }
            if let url = try? PDFDocumentService.ensureSamplePDF(documentId: docId, title: "Tài liệu offline (\(docId))") {
                pushVC(PDFReaderViewController(pdfURL: url, documentTitle: "Tài liệu offline"))
            }
            return
        }

        guard let lesson = displayedLessons.itemAtIndex(index: indexPath.row) else { return }
        if lesson.publicationStatus == .archived {
            BasePopupViewController.show(
                from: self,
                title: "Bài học đã được gỡ",
                content: "“\(lesson.title)” không còn nằm trong danh sách xuất bản. Bạn có muốn xóa khỏi danh sách đã lưu không?",
                confirmTitle: "Xóa khỏi đã lưu",
                cancelTitle: "Giữ lại",
                onConfirm: { LearningStore.shared.toggleSave(lessonId: lesson.id) }
            )
            return
        }
        pushVC(LessonDetailViewController(lessonId: lesson.id))
    }
}
