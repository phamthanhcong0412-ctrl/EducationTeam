import UIKit

final class AttachmentTableViewCell: UITableViewCell {
    @IBOutlet private weak var containerView: UIView!
    @IBOutlet private weak var iconImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var openButton: UIButton!
    @IBOutlet private weak var downloadButton: UIButton!

    var onOpen: (() -> Void)?
    var onDownload: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        containerView.backgroundColor = AppColor.shared.surface
        containerView.layer.cornerRadius = 16
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = AppColor.shared.separator.cgColor

        titleLabel.textColor = AppColor.shared.textPrimary
        subtitleLabel.textColor = AppColor.shared.textSecondary
        openButton.setTitleColor(AppColor.shared.primary, for: .normal)
    }

    func configure(attachment: Attachment, isDownloaded: Bool) {
        iconImageView.image = UIImage(systemName: attachment.isPDF ? "doc.richtext.fill" : "doc.text.fill")
        iconImageView.tintColor = attachment.isPDF ? AppColor.shared.primary : AppColor.shared.accent
        titleLabel.text = attachment.title
        let stateText = isDownloaded ? "Đã tải offline" : (attachment.allowDownload ? "Cho phép tải" : "Chỉ đọc trực tuyến")
        subtitleLabel.text = "\(attachment.fileSize) · \(stateText)"

        downloadButton.isHidden = !attachment.allowDownload
        let downloadIcon = UIImage(systemName: isDownloaded ? "checkmark.circle.fill" : "arrow.down.circle")
        downloadButton.setImage(downloadIcon, for: .normal)
        downloadButton.tintColor = isDownloaded ? AppColor.shared.secondary : AppColor.shared.primary
    }

    @IBAction private func onOpenTapped(_ sender: UIButton) {
        onOpen?()
    }

    @IBAction private func onDownloadTapped(_ sender: UIButton) {
        onDownload?()
    }
}
