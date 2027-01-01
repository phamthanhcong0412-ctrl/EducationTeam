import UIKit

final class ExerciseOptionTableViewCell: UITableViewCell {
    enum VisualState { case idle, selected, correct, wrong }

    @IBOutlet private weak var containerView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var stateImageView: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        containerView.layer.cornerRadius = 16
        containerView.layer.borderWidth = 2
        titleLabel.textColor = AppColor.shared.textPrimary
    }

    func configure(title: String, state: VisualState) {
        titleLabel.text = title
        switch state {
        case .idle:
            containerView.backgroundColor = AppColor.shared.surface
            containerView.layer.borderColor = AppColor.shared.separator.cgColor
            stateImageView.image = UIImage(systemName: "circle")
            stateImageView.tintColor = AppColor.shared.textSecondary.withAlphaComponent(0.5)
        case .selected:
            containerView.backgroundColor = AppColor.shared.primary.withAlphaComponent(0.10)
            containerView.layer.borderColor = AppColor.shared.primary.cgColor
            stateImageView.image = UIImage(systemName: "largecircle.fill.circle")
            stateImageView.tintColor = AppColor.shared.primary
        case .correct:
            containerView.backgroundColor = AppColor.shared.secondary.withAlphaComponent(0.14)
            containerView.layer.borderColor = AppColor.shared.secondary.cgColor
            stateImageView.image = UIImage(systemName: "checkmark.circle.fill")
            stateImageView.tintColor = AppColor.shared.secondary
        case .wrong:
            containerView.backgroundColor = AppColor.shared.danger.withAlphaComponent(0.10)
            containerView.layer.borderColor = AppColor.shared.danger.cgColor
            stateImageView.image = UIImage(systemName: "xmark.circle.fill")
            stateImageView.tintColor = AppColor.shared.danger
        }
    }
}
