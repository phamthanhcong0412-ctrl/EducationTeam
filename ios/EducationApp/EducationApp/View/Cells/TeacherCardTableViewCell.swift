import UIKit

final class TeacherCardTableViewCell: UITableViewCell {
    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var avatarImageView: UIImageView!
    @IBOutlet private weak var badgeLabel: UILabel!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var profileButton: UIButton!
    @IBOutlet private weak var followButton: UIButton!

    var onOpenProfile: (() -> Void)?
    var onToggleFollow: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.backgroundColor = AppColor.shared.surface
        cardView.layer.cornerRadius = 20
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = AppColor.shared.separator.cgColor

        avatarImageView.tintColor = AppColor.shared.primary
        avatarImageView.layer.cornerRadius = 28
        avatarImageView.clipsToBounds = true

        badgeLabel.textColor = AppColor.shared.primary
        nameLabel.textColor = AppColor.shared.textPrimary
        titleLabel.textColor = AppColor.shared.textSecondary

        profileButton.layer.cornerRadius = 14
        profileButton.backgroundColor = AppColor.shared.background
        profileButton.setTitleColor(AppColor.shared.textPrimary, for: .normal)

        followButton.layer.cornerRadius = 14
    }

    func configure(teacher: Teacher, isFollowed: Bool) {
        avatarImageView.setImage(url: teacher.avatarURL, placeholder: UIImage(systemName: "person.crop.circle.fill"))
        badgeLabel.text = teacher.isPrimary ? "Giáo viên chính" : "Giáo viên minh họa"
        nameLabel.text = teacher.name
        titleLabel.text = teacher.title

        if isFollowed {
            followButton.setTitle("Đang theo dõi", for: .normal)
            followButton.backgroundColor = AppColor.shared.secondary.withAlphaComponent(0.16)
            followButton.setTitleColor(AppColor.shared.secondary, for: .normal)
        } else {
            followButton.setTitle("Theo dõi", for: .normal)
            followButton.backgroundColor = AppColor.shared.primary
            followButton.setTitleColor(AppColor.shared.textOnPrimary, for: .normal)
        }
    }

    @IBAction private func onProfileTapped(_ sender: UIButton) {
        onOpenProfile?()
    }

    @IBAction private func onFollowTapped(_ sender: UIButton) {
        onToggleFollow?()
    }
}
