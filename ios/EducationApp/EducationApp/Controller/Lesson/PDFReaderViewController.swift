import PDFKit
import UIKit

final class PDFReaderViewController: BaseViewController {
    @IBOutlet private weak var statusBarView: UIView!
    @IBOutlet private weak var statusBarHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var navBarView: UIView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var pdfContainerView: UIView!
    @IBOutlet private weak var pageCounterLabel: UILabel!

    private let pdfURL: URL
    private let documentTitle: String
    private let pdfView = PDFView()

    init(pdfURL: URL, documentTitle: String) {
        self.pdfURL = pdfURL
        self.documentTitle = documentTitle
        super.init(nibName: "PDFReaderViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.pdfURL = URL(fileURLWithPath: "/tmp/sample.pdf")
        self.documentTitle = "Trình đọc PDF"
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadDocument()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        statusBarHeightConstraint.constant = statusBarHeight
    }

    private func setupUI() {
        statusBarView.backgroundColor = AppColor.shared.surface
        navBarView.backgroundColor = AppColor.shared.surface
        view.backgroundColor = AppColor.shared.background

        titleLabel.text = documentTitle
        titleLabel.textColor = AppColor.shared.textPrimary
        pageCounterLabel.textColor = AppColor.shared.textSecondary

        pdfView.translatesAutoresizingMaskIntoConstraints = false
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfContainerView.addSubview(pdfView)
        NSLayoutConstraint.activate([
            pdfView.topAnchor.constraint(equalTo: pdfContainerView.topAnchor),
            pdfView.leadingAnchor.constraint(equalTo: pdfContainerView.leadingAnchor),
            pdfView.trailingAnchor.constraint(equalTo: pdfContainerView.trailingAnchor),
            pdfView.bottomAnchor.constraint(equalTo: pdfContainerView.bottomAnchor)
        ])

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updatePageCounter),
            name: .PDFViewPageChanged,
            object: pdfView
        )
    }

    private func loadDocument() {
        pdfView.document = PDFDocument(url: pdfURL)
        updatePageCounter()
    }

    @objc private func updatePageCounter() {
        guard let doc = pdfView.document else {
            pageCounterLabel.text = "Không thể đọc tệp PDF"
            return
        }
        let current = pdfView.currentPage.map { doc.index(for: $0) + 1 } ?? 1
        pageCounterLabel.text = "Trang \(current) / \(max(1, doc.pageCount)) · Chụm hai ngón để phóng to"
    }

    @IBAction private func onBackTapped(_ sender: UIButton) {
        popVC()
    }
}
