import UIKit

final class ExerciseViewController: BaseViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var progressLabel: UILabel!
    @IBOutlet private weak var progressBar: UIProgressView!
    @IBOutlet private weak var promptLabel: UILabel!
    @IBOutlet private weak var optionsTableView: UITableView!
    @IBOutlet private weak var matchingContainerView: UIView!
    @IBOutlet private weak var matchingLeftStackView: UIStackView!
    @IBOutlet private weak var matchingRightStackView: UIStackView!
    @IBOutlet private weak var feedbackLabel: UILabel!
    @IBOutlet private weak var hintLabel: UILabel!
    @IBOutlet private weak var summaryCardView: UIView!
    @IBOutlet private weak var summaryScoreLabel: UILabel!
    @IBOutlet private weak var summaryReviewLabel: UILabel!
    @IBOutlet private weak var primaryButton: UIButton!
    @IBOutlet private weak var primaryButtonHeightConstraint: NSLayoutConstraint!

    private let lessonId: String
    private let session: ExerciseGradingSession

    init(lessonId: String) {
        self.lessonId = lessonId
        let setId = MockCatalog.lessons.first(where: { $0.id == lessonId })?.exerciseSetId
        let questions = setId.flatMap { MockCatalog.exercises[$0] } ?? []
        self.session = ExerciseGradingSession(questions: questions)
        super.init(nibName: "ExerciseViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.lessonId = "lesson-g3-math-1"
        self.session = ExerciseGradingSession(questions: MockCatalog.exercises["exercise-g3-math-1"] ?? [])
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        renderCurrentState()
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
        progressLabel.textColor = AppColor.shared.textSecondary
        progressBar.trackTintColor = AppColor.shared.separator
        progressBar.progressTintColor = AppColor.shared.primary
        promptLabel.textColor = AppColor.shared.textPrimary

        optionsTableView.backgroundColor = .clear
        optionsTableView.separatorStyle = .none
        optionsTableView.dataSource = self
        optionsTableView.delegate = self
        optionsTableView.rowHeight = UITableView.automaticDimension
        optionsTableView.estimatedRowHeight = 68
        optionsTableView.registerNibCell(ExerciseOptionTableViewCell.self)

        hintLabel.backgroundColor = AppColor.shared.accent.withAlphaComponent(0.28)
        hintLabel.textColor = AppColor.shared.textPrimary
        hintLabel.layer.cornerRadius = 12
        hintLabel.clipsToBounds = true

        summaryCardView.backgroundColor = AppColor.shared.surface
        summaryCardView.layer.cornerRadius = 20
        summaryScoreLabel.textColor = AppColor.shared.textPrimary
        summaryReviewLabel.textColor = AppColor.shared.textSecondary

        primaryButton.layer.cornerRadius = 16
        primaryButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)
        primaryButtonHeightConstraint.constant = LearningStore.shared.gradeBand.primaryButtonHeight
    }

    private func renderCurrentState() {
        if session.isFinished {
            progressLabel.text = "Hoàn thành"
            progressBar.progress = 1.0
            promptLabel.isHidden = true
            optionsTableView.isHidden = true
            matchingContainerView.isHidden = true
            feedbackLabel.isHidden = true
            hintLabel.isHidden = true
            summaryCardView.isHidden = false
            summaryScoreLabel.text = "Đúng ngay lần đầu: \(session.firstTryCorrectCount)/\(session.questions.count) câu"
            summaryReviewLabel.text = session.reviewTopics.isEmpty
                ? "Xuất sắc! Con đã nắm rất chắc bài học này."
                : "Phần nên xem lại:\n" + session.reviewTopics.map { "• \($0)" }.joined(separator: "\n")
            primaryButton.setTitle("Đánh dấu đã học & Quay lại", for: .normal)
            primaryButton.backgroundColor = AppColor.shared.secondary
            primaryButton.isEnabled = true
            primaryButton.alpha = 1
            return
        }

        summaryCardView.isHidden = true
        promptLabel.isHidden = false

        guard let question = session.currentQuestion else { return }
        let total = max(1, session.questions.count)
        let ratio = Float(session.currentIndex + (session.isCheckedCorrect == true ? 1 : 0)) / Float(total)
        progressLabel.text = "Câu \(session.currentIndex + 1)/\(total)"
        progressBar.progress = ratio
        promptLabel.text = question.prompt

        if question.type == .matching {
            optionsTableView.isHidden = true
            matchingContainerView.isHidden = false
            rebuildMatchingButtons(for: question)
        } else {
            optionsTableView.isHidden = false
            matchingContainerView.isHidden = true
            optionsTableView.reloadData()
        }

        if session.isCheckedCorrect == true {
            feedbackLabel.isHidden = false
            feedbackLabel.textColor = AppColor.shared.secondary
            feedbackLabel.text = "Chính xác! \(question.explanation)"
            hintLabel.isHidden = true
            primaryButton.setTitle(session.currentIndex + 1 >= session.questions.count ? "Xem kết quả" : "Câu tiếp theo", for: .normal)
            primaryButton.backgroundColor = AppColor.shared.secondary
            primaryButton.isEnabled = true
            primaryButton.alpha = 1
        } else if session.isCheckedCorrect == false {
            feedbackLabel.isHidden = false
            feedbackLabel.textColor = AppColor.shared.danger
            feedbackLabel.text = "Chưa đúng lắm, con thử lại nhé!"
            hintLabel.isHidden = !session.shouldShowHint
            hintLabel.text = "  Gợi ý của cô: \(question.hint)  "
            primaryButton.setTitle("Kiểm tra đáp án", for: .normal)
            primaryButton.backgroundColor = AppColor.shared.primary
            primaryButton.isEnabled = session.canSubmit
            primaryButton.alpha = session.canSubmit ? 1 : 0.45
        } else {
            feedbackLabel.isHidden = true
            hintLabel.isHidden = true
            primaryButton.setTitle("Kiểm tra đáp án", for: .normal)
            primaryButton.backgroundColor = AppColor.shared.primary
            primaryButton.isEnabled = session.canSubmit
            primaryButton.alpha = session.canSubmit ? 1 : 0.45
        }
    }

    private func rebuildMatchingButtons(for question: Exercise) {
        matchingLeftStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        matchingRightStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        for (index, pair) in question.matchingPairs.enumerated() {
            let leftButton = UIButton(type: .system)
            var title = pair.left
            if let chosen = session.matchedPairs[pair.id] {
                title += " → \(chosen)"
            }
            leftButton.setTitle(title, for: .normal)
            leftButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
            leftButton.titleLabel?.numberOfLines = 2
            leftButton.layer.cornerRadius = 14
            leftButton.layer.borderWidth = 2
            let isActive = session.activeLeftId == pair.id
            leftButton.backgroundColor = isActive ? AppColor.shared.primary.withAlphaComponent(0.14) : AppColor.shared.surface
            leftButton.layer.borderColor = (isActive ? AppColor.shared.primary : AppColor.shared.separator).cgColor
            leftButton.setTitleColor(AppColor.shared.textPrimary, for: .normal)
            leftButton.heightAnchor.constraint(equalToConstant: 54).isActive = true
            leftButton.tag = index
            leftButton.addTarget(self, action: #selector(onMatchingLeftTapped(_:)), for: .touchUpInside)
            matchingLeftStackView.addArrangedSubview(leftButton)
        }

        let reversedPairs = Array(question.matchingPairs.reversed())
        for (index, pair) in reversedPairs.enumerated() {
            let rightButton = UIButton(type: .system)
            rightButton.setTitle(pair.right, for: .normal)
            rightButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
            rightButton.layer.cornerRadius = 14
            rightButton.layer.borderWidth = 1
            rightButton.backgroundColor = AppColor.shared.surface
            rightButton.layer.borderColor = AppColor.shared.separator.cgColor
            rightButton.setTitleColor(AppColor.shared.textPrimary, for: .normal)
            rightButton.heightAnchor.constraint(equalToConstant: 54).isActive = true
            rightButton.tag = index
            rightButton.addTarget(self, action: #selector(onMatchingRightTapped(_:)), for: .touchUpInside)
            matchingRightStackView.addArrangedSubview(rightButton)
        }
    }

    @objc private func onMatchingLeftTapped(_ sender: UIButton) {
        guard let pair = session.currentQuestion?.matchingPairs.itemAtIndex(index: sender.tag) else { return }
        session.tapLeft(pair.id)
        renderCurrentState()
    }

    @objc private func onMatchingRightTapped(_ sender: UIButton) {
        let reversedPairs = Array((session.currentQuestion?.matchingPairs ?? []).reversed())
        guard let pair = reversedPairs.itemAtIndex(index: sender.tag) else { return }
        session.tapRight(pair.right)
        renderCurrentState()
    }

    @IBAction private func onBackTapped(_ sender: UIButton) {
        popVC()
    }

    @IBAction private func onPrimaryActionTapped(_ sender: UIButton) {
        if session.isFinished {
            LearningStore.shared.recordExerciseScore(
                lessonId: lessonId,
                score: session.firstTryCorrectCount,
                total: session.questions.count
            )
            LearningStore.shared.toggleLessonCompleted(lessonId: lessonId, explicit: true)
            popVC()
            return
        }

        if session.isCheckedCorrect == true {
            session.advance()
        } else {
            _ = session.checkAnswer()
        }
        renderCurrentState()
    }

    // MARK: - UITableViewDataSource & Delegate

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        session.currentQuestion?.options.count ?? 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(ExerciseOptionTableViewCell.self, for: indexPath)
        guard let question = session.currentQuestion,
              let option = question.options.itemAtIndex(index: indexPath.row) else {
            return cell
        }
        let state: ExerciseOptionTableViewCell.VisualState
        if session.isCheckedCorrect == true && option == question.correctAnswer {
            state = .correct
        } else if session.isCheckedCorrect == false && session.selectedOption == option {
            state = .wrong
        } else if session.selectedOption == option {
            state = .selected
        } else {
            state = .idle
        }
        cell.configure(title: option, state: state)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let option = session.currentQuestion?.options.itemAtIndex(index: indexPath.row) else { return }
        session.selectOption(option)
        renderCurrentState()
    }
}
