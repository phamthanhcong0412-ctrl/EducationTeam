import UIKit
import WebKit

final class LessonDetailViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var navTitleLabel: UILabel!
    @IBOutlet private weak var saveButton: UIButton!
    @IBOutlet private weak var videoContainerView: UIView!
    @IBOutlet private weak var videoPlaceholderLabel: UILabel!
    @IBOutlet private weak var lessonTitleLabel: UILabel!
    @IBOutlet private weak var lessonMetaLabel: UILabel!
    @IBOutlet private weak var completeButton: UIButton!
    @IBOutlet private weak var completeButtonHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var sectionSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var contentCardView: UIView!
    @IBOutlet private weak var bodyTextLabel: UILabel!
    @IBOutlet private weak var attachmentsTableView: UITableView!
    @IBOutlet private weak var attachmentsHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var secondaryActionButton: UIButton!

    private let lessonId: String
    private var lesson: Lesson?
    private var webView: WKWebView?

    init(lessonId: String) {
        self.lessonId = lessonId
        super.init(nibName: "LessonDetailViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.lessonId = "lesson-g3-math-1"
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadLesson()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshDynamicStates()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint.constant = statusBarHeight
    }

    private func setupUI() {
        statusBarView.backgroundColor = AppColor.shared.surface
        navBarView.backgroundColor = AppColor.shared.surface
        view.backgroundColor = AppColor.shared.background

        navTitleLabel.textColor = AppColor.shared.textPrimary
        videoContainerView.backgroundColor = UIColor(hex: 0x151A2E)
        videoContainerView.layer.cornerRadius = 18
        videoContainerView.clipsToBounds = true

        lessonTitleLabel.textColor = AppColor.shared.textPrimary
        lessonMetaLabel.textColor = AppColor.shared.textSecondary

        completeButton.layer.cornerRadius = 16
        completeButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)

        contentCardView.backgroundColor = AppColor.shared.surface
        contentCardView.layer.cornerRadius = 20
        contentCardView.layer.borderWidth = 1
        contentCardView.layer.borderColor = AppColor.shared.separator.cgColor
        bodyTextLabel.textColor = AppColor.shared.textPrimary

        secondaryActionButton.layer.cornerRadius = 16
        secondaryActionButton.backgroundColor = AppColor.shared.secondary
        secondaryActionButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)

        attachmentsTableView.backgroundColor = .clear
        attachmentsTableView.separatorStyle = .none
        attachmentsTableView.isScrollEnabled = false
        attachmentsTableView.dataSource = self
        attachmentsTableView.delegate = self
        attachmentsTableView.rowHeight = 78
        attachmentsTableView.registerNibCell(AttachmentTableViewCell.self)
    }

    private func loadLesson() {
        let store = LearningStore.shared
        guard let found = MockCatalog.lessons.first(where: {
            $0.id == lessonId && AccessControl.isAccessible($0, joinedGroupIds: store.joinedGroupIds)
        }) else {
            lessonTitleLabel.text = "Bài học không khả dụng"
            lessonMetaLabel.text = "Bài giảng đã bị gỡ hoặc thuộc nhóm riêng."
            videoContainerView.isHidden = true
            completeButton.isHidden = true
            sectionSegmentedControl.isHidden = true
            contentCardView.isHidden = true
            return
        }

        lesson = found
        if store.progressMap[found.id] == nil {
            store.markLessonInProgress(lessonId: found.id, progress: 0.25)
        }

        lessonTitleLabel.text = found.title
        lessonMetaLabel.text = "Lớp \(found.gradeId) · \(MockCatalog.teacherName(for: found.teacherId))"
        setupVideoArea(for: found)
        refreshDynamicStates()
        renderSelectedSection()
    }

    private func setupVideoArea(for lesson: Lesson) {
        webView?.removeFromSuperview()
        webView = nil

        let hasVideoBlock = (lesson.youtubeVideoId != nil || lesson.youtubeUnavailableNote != nil)
        videoContainerView.isHidden = !hasVideoBlock
        guard hasVideoBlock else { return }

        if LearningStore.shared.simulationMode == .offline {
            videoPlaceholderLabel.isHidden = false
            videoPlaceholderLabel.text = "Cần kết nối mạng để phát video YouTube.\nCon vẫn đọc được tài liệu PDF đã tải offline."
            return
        }

        if let videoId = lesson.youtubeVideoId, !videoId.isEmpty,
           let embedURL = URL(string: "https://www.youtube-nocookie.com/embed/\(videoId)?playsinline=1&rel=0") {
            videoPlaceholderLabel.isHidden = true
            let config = WKWebViewConfiguration()
            config.allowsInlineMediaPlayback = true
            let wk = WKWebView(frame: .zero, configuration: config)
            wk.translatesAutoresizingMaskIntoConstraints = false
            wk.scrollView.isScrollEnabled = false
            videoContainerView.addSubview(wk)
            NSLayoutConstraint.activate([
                wk.topAnchor.constraint(equalTo: videoContainerView.topAnchor),
                wk.leadingAnchor.constraint(equalTo: videoContainerView.leadingAnchor),
                wk.trailingAnchor.constraint(equalTo: videoContainerView.trailingAnchor),
                wk.bottomAnchor.constraint(equalTo: videoContainerView.bottomAnchor)
            ])
            wk.load(URLRequest(url: embedURL))
            self.webView = wk
        } else {
            videoPlaceholderLabel.isHidden = false
            videoPlaceholderLabel.text = lesson.youtubeUnavailableNote ?? "Video chưa khả dụng."
        }
    }

    private func refreshDynamicStates() {
        let store = LearningStore.shared
        let isSaved = store.savedLessonIds.contains(lessonId)
        saveButton.setImage(UIImage(systemName: isSaved ? "bookmark.fill" : "bookmark"), for: .normal)
        saveButton.tintColor = isSaved ? AppColor.shared.primary : AppColor.shared.textSecondary

        let isCompleted = store.progressMap[lessonId]?.isCompleted ?? false
        completeButton.setTitle(isCompleted ? "Bỏ đánh dấu đã học" : "Đánh dấu đã học", for: .normal)
        completeButton.backgroundColor = isCompleted ? AppColor.shared.secondary : AppColor.shared.primary
        completeButtonHeightConstraint.constant = store.gradeBand.primaryButtonHeight
        attachmentsTableView.reloadData()
    }

    private func renderSelectedSection() {
        guard let lesson = lesson else { return }
        switch sectionSegmentedControl.selectedSegmentIndex {
        case 0: // Content & Attachments
            var lines = ["Tóm tắt:\n\(lesson.summary)"]
            if !lesson.objectives.isEmpty {
                let objectivesText = lesson.objectives.map { "• \($0)" }.joined(separator: "\n")
                lines.append("\nMục tiêu bài học:\n\(objectivesText)")
            }
            bodyTextLabel.text = lines.joined(separator: "\n")
            attachmentsTableView.isHidden = lesson.attachments.isEmpty
            attachmentsHeightConstraint.constant = CGFloat(lesson.attachments.count) * 78
            secondaryActionButton.isHidden = true
            attachmentsTableView.reloadData()

        case 1: // Outline
            attachmentsTableView.isHidden = true
            attachmentsHeightConstraint.constant = 0
            guard let outlineId = lesson.outlineId, let outline = MockCatalog.outlines[outlineId] else {
                bodyTextLabel.text = "Bài học này chưa có đề cương riêng."
                secondaryActionButton.isHidden = true
                return
            }
            switch outline.format {
            case .structured:
                var chunks: [String] = [outline.title]
                for section in outline.structuredContent ?? [] {
                    chunks.append("\n\(section.heading)")
                    chunks.append(contentsOf: section.bullets.map { "• \($0)" })
                    if let example = section.example {
                        chunks.append("Ví dụ: \(example)")
                    }
                }
                bodyTextLabel.text = chunks.joined(separator: "\n")
                secondaryActionButton.isHidden = true
            case .pdf:
                bodyTextLabel.text = "\(outline.title)\n\nĐịnh dạng PDF (\(outline.fileSize ?? "510 KB")). Bấm nút bên dưới để mở trình đọc PDFKit."
                secondaryActionButton.setTitle("Mở đề cương PDF (PDFKit)", for: .normal)
                secondaryActionButton.isHidden = false
            case .docx:
                bodyTextLabel.text = "\(outline.title)\n\nĐịnh dạng Word (.docx) chưa hỗ trợ đọc trực tiếp trong trình xem PDF."
                secondaryActionButton.isHidden = true
            case .none:
                bodyTextLabel.text = "Bài học này chưa có đề cương riêng."
                secondaryActionButton.isHidden = true
            }

        default: // Practice
            attachmentsTableView.isHidden = true
            attachmentsHeightConstraint.constant = 0
            let exercises = lesson.exerciseSetId.flatMap { MockCatalog.exercises[$0] } ?? []
            if exercises.isEmpty {
                bodyTextLabel.text = "Cô giáo chưa gắn bộ câu hỏi luyện tập cho bài học này."
                secondaryActionButton.isHidden = true
            } else {
                bodyTextLabel.text = "Bộ luyện tập gồm \(exercises.count) câu hỏi.\nKhông giới hạn thời gian. Trả lời sai 2 lần liên tiếp sẽ có gợi ý của cô."
                secondaryActionButton.setTitle("Bắt đầu luyện tập", for: .normal)
                secondaryActionButton.isHidden = false
            }
        }
    }

    @IBAction private func onBackTapped(_ sender: UIButton) {
        popVC()
    }

    @IBAction private func onSaveTapped(_ sender: UIButton) {
        LearningStore.shared.toggleSave(lessonId: lessonId)
        refreshDynamicStates()
    }

    @IBAction private func onCompleteTapped(_ sender: UIButton) {
        LearningStore.shared.toggleLessonCompleted(lessonId: lessonId)
        refreshDynamicStates()
    }

    @IBAction private func onSectionChanged(_ sender: UISegmentedControl) {
        renderSelectedSection()
    }

    @IBAction private func onSecondaryActionTapped(_ sender: UIButton) {
        guard let lesson = lesson else { return }
        if sectionSegmentedControl.selectedSegmentIndex == 1 {
            if let outlineId = lesson.outlineId, let outline = MockCatalog.outlines[outlineId],
               let url = try? PDFDocumentService.ensureSamplePDF(documentId: outline.id, title: outline.title) {
                pushVC(PDFReaderViewController(pdfURL: url, documentTitle: outline.title))
            }
        } else {
            pushVC(ExerciseViewController(lessonId: lesson.id))
        }
    }

    // MARK: - Attachments Table

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        lesson?.attachments.count ?? 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(AttachmentTableViewCell.self, for: indexPath)
        if let attachment = lesson?.attachments.itemAtIndex(index: indexPath.row) {
            let isDownloaded = LearningStore.shared.downloadedDocumentIds.contains(attachment.id)
            cell.configure(attachment: attachment, isDownloaded: isDownloaded)
            cell.onOpen = { [weak self] in self?.openAttachment(attachment) }
            cell.onDownload = { [weak self] in self?.downloadAttachment(attachment) }
        }
        return cell
    }

    private func openAttachment(_ attachment: Attachment) {
        if attachment.isBrokenDemo {
            showAlert("Không thể mở tệp tài liệu do tệp minh họa bị lỗi.")
            return
        }
        if LearningStore.shared.simulationMode == .offline && !LearningStore.shared.downloadedDocumentIds.contains(attachment.id) {
            showAlert(EResponseErrorType.offline.message)
            return
        }
        if !attachment.isPDF {
            showAlert("Định dạng Word (.docx) chưa hỗ trợ mở trực tiếp trong trình xem PDF.")
            return
        }
        if let url = try? PDFDocumentService.ensureSamplePDF(documentId: attachment.id, title: attachment.title) {
            pushVC(PDFReaderViewController(pdfURL: url, documentTitle: attachment.title))
        }
    }

    private func downloadAttachment(_ attachment: Attachment) {
        guard attachment.allowDownload, !attachment.isBrokenDemo else { return }
        if attachment.isPDF {
            _ = try? PDFDocumentService.ensureSamplePDF(documentId: attachment.id, title: attachment.title)
        }
        LearningStore.shared.markDownloaded(documentId: attachment.id)
        refreshDynamicStates()
        showToast("Đã tải tài liệu để đọc offline trong Thư viện.")
    }
}
