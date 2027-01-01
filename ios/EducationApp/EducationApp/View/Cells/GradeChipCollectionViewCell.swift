import UIKit

final class GradeChipCollectionViewCell: UICollectionViewCell {
    @IBOutlet private weak var containerView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        containerView.layer.cornerRadius = 16
        containerView.layer.borderWidth = 1
    }

    func configure(title: String, isSelectedGrade: Bool) {
        titleLabel.text = title
        if isSelectedGrade {
            containerView.backgroundColor = AppColor.shared.primary
            containerView.layer.borderColor = UIColor.clear.cgColor
            titleLabel.textColor = AppColor.shared.textOnPrimary
        } else {
            containerView.backgroundColor = AppColor.shared.surface
            containerView.layer.borderColor = AppColor.shared.separator.cgColor
            titleLabel.textColor = AppColor.shared.textPrimary
        }
    }
}
