import UIKit

final class LessonCardTableViewCell: UITableViewCell {
    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var groupBadgeLabel: UILabel!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var metaLabel: UILabel!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var progressBar: UIProgressView!
    @IBOutlet private weak var saveButton: UIButton!

    var onToggleSave: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.backgroundColor = AppColor.shared.surface
        cardView.layer.cornerRadius = 18
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = AppColor.shared.separator.cgColor

        groupBadgeLabel.textColor = AppColor.shared.primary
        titleLabel.textColor = AppColor.shared.textPrimary
        metaLabel.textColor = AppColor.shared.textSecondary
        progressBar.trackTintColor = AppColor.shared.separator
        progressBar.layer.cornerRadius = 4
        progressBar.clipsToBounds = true
    }

    func configure(lesson: Lesson,
                   progress: LessonProgress?,
                   isSaved: Bool,
                   gradeBand: GradeBand) {
        groupBadgeLabel.isHidden = lesson.visibility != .groupOnly
        groupBadgeLabel.text = "Nội dung nhóm riêng"

        titleLabel.text = lesson.title
        titleLabel.font = gradeBand == .early
            ? .systemFont(ofSize: 18, weight: .bold)
            : .systemFont(ofSize: 16, weight: .semibold)

        let teacher = MockCatalog.teacherName(for: lesson.teacherId)
        let subject = MockCatalog.subjectShortName(for: lesson.subjectId)
        metaLabel.text = "\(teacher) · \(subject) · Lớp \(lesson.gradeId)"

        let bookmarkImage = UIImage(systemName: isSaved ? "bookmark.fill" : "bookmark")
        saveButton.setImage(bookmarkImage, for: .normal)
        saveButton.tintColor = isSaved ? AppColor.shared.primary : AppColor.shared.textSecondary

        if let progress = progress {
            if progress.isCompleted {
                statusLabel.isHidden = false
                statusLabel.text = "Đã hoàn thành"
                statusLabel.textColor = AppColor.shared.secondary
                progressBar.isHidden = false
                progressBar.progress = 1.0
                progressBar.progressTintColor = AppColor.shared.secondary
            } else if progress.videoProgress > 0 {
                statusLabel.isHidden = false
                statusLabel.text = "Đang học · \(Int(progress.videoProgress * 100))%"
                statusLabel.textColor = AppColor.shared.primary
                progressBar.isHidden = false
                progressBar.progress = Float(min(1.0, max(0.05, progress.videoProgress)))
                progressBar.progressTintColor = AppColor.shared.primary
            } else {
                statusLabel.isHidden = true
                progressBar.isHidden = true
            }
        } else {
            statusLabel.isHidden = true
            progressBar.isHidden = true
        }
    }

    @IBAction private func onSaveTapped(_ sender: UIButton) {
        onToggleSave?()
    }
}
