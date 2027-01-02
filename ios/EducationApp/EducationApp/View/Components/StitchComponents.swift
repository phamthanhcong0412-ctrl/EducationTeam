import PDFKit
import SwiftUI
import UIKit
import WebKit

// MARK: - Avatar chữ cái tròn nền hồng phấn #F5B7B8

/// Avatar tròn hiển thị 2 chữ cái đầu (ví dụ: `GB`, `MA`) đúng theo thiết kế Stitch.
struct InitialsAvatarView: View {
    let name: String
    var size: CGFloat = 40

    var body: some View {
        Text(LearningHelpers.initials(from: name))
            .font(AppFont.display(size * 0.34, weight: .bold))
            .foregroundColor(AppTheme.inkNavy)
            .frame(width: size, height: size)
            .background(Circle().fill(AppTheme.blushPink))
            .accessibilityLabel(name)
    }
}

// MARK: - Minh họa nét mực & mảng màu pastel theo từng môn học

/// Minh họa vector vẽ bằng `Canvas` theo phong cách Stitch (nét mực #27293F + mảng pastel).
struct SubjectIllustrationView: View {
    let subjectId: String
    var size: CGFloat = 32

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            let ink = AppTheme.inkNavy
            let accent = AppTheme.subjectAccent(for: subjectId)
            let lineWidth = max(1.6, w * 0.065)
            let strokeStyle = StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)

            switch subjectId {
            case "math":
                // Vòng tròn hồng nhạt + dấu cộng/trừ/nhân/bằng nét mực
                let circleRect = CGRect(x: w * 0.14, y: h * 0.18, width: w * 0.44, height: h * 0.44)
                context.fill(Path(ellipseIn: circleRect), with: .color(accent.opacity(0.65)))

                var plus = Path()
                plus.move(to: CGPoint(x: w * 0.25, y: h * 0.36))
                plus.addLine(to: CGPoint(x: w * 0.50, y: h * 0.36))
                plus.move(to: CGPoint(x: w * 0.375, y: h * 0.235))
                plus.addLine(to: CGPoint(x: w * 0.375, y: h * 0.485))
                context.stroke(plus, with: .color(ink), style: strokeStyle)

                var eq = Path()
                eq.move(to: CGPoint(x: w * 0.56, y: h * 0.62))
                eq.addLine(to: CGPoint(x: w * 0.80, y: h * 0.62))
                eq.move(to: CGPoint(x: w * 0.56, y: h * 0.74))
                eq.addLine(to: CGPoint(x: w * 0.80, y: h * 0.74))
                context.stroke(eq, with: .color(ink), style: strokeStyle)

                let dotRect = CGRect(x: w * 0.20, y: h * 0.66, width: w * 0.22, height: h * 0.12)
                context.fill(Path(roundedRect: dotRect, cornerRadius: 3), with: .color(ink))

            case "vietnamese":
                // Cuốn sách mở + điểm nhấn vàng bơ
                let leftPage = Path(roundedRect: CGRect(x: w * 0.12, y: h * 0.22, width: w * 0.36, height: h * 0.56), cornerRadius: 4)
                let rightPage = Path(roundedRect: CGRect(x: w * 0.52, y: h * 0.22, width: w * 0.36, height: h * 0.56), cornerRadius: 4)
                context.fill(rightPage, with: .color(accent.opacity(0.65)))
                context.fill(leftPage, with: .color(.white))
                context.stroke(leftPage, with: .color(ink), style: strokeStyle)
                context.stroke(rightPage, with: .color(ink), style: strokeStyle)

                var lines = Path()
                lines.move(to: CGPoint(x: w * 0.21, y: h * 0.40))
                lines.addLine(to: CGPoint(x: w * 0.40, y: h * 0.40))
                lines.move(to: CGPoint(x: w * 0.21, y: h * 0.55))
                lines.addLine(to: CGPoint(x: w * 0.36, y: h * 0.55))
                lines.move(to: CGPoint(x: w * 0.60, y: h * 0.40))
                lines.addLine(to: CGPoint(x: w * 0.79, y: h * 0.40))
                context.stroke(lines, with: .color(ink), style: strokeStyle)

            case "science":
                // Bình thí nghiệm đáy tam giác + dung dịch xanh bạc hà
                var flask = Path()
                flask.move(to: CGPoint(x: w * 0.39, y: h * 0.16))
                flask.addLine(to: CGPoint(x: w * 0.61, y: h * 0.16))
                flask.move(to: CGPoint(x: w * 0.43, y: h * 0.16))
                flask.addLine(to: CGPoint(x: w * 0.43, y: h * 0.42))
                flask.addLine(to: CGPoint(x: w * 0.18, y: h * 0.80))
                flask.addLine(to: CGPoint(x: w * 0.82, y: h * 0.80))
                flask.addLine(to: CGPoint(x: w * 0.57, y: h * 0.42))
                flask.addLine(to: CGPoint(x: w * 0.57, y: h * 0.16))

                var liquid = Path()
                liquid.move(to: CGPoint(x: w * 0.31, y: h * 0.60))
                liquid.addLine(to: CGPoint(x: w * 0.69, y: h * 0.60))
                liquid.addLine(to: CGPoint(x: w * 0.80, y: h * 0.78))
                liquid.addLine(to: CGPoint(x: w * 0.20, y: h * 0.78))
                liquid.closeSubpath()

                context.fill(liquid, with: .color(accent.opacity(0.75)))
                context.stroke(flask, with: .color(ink), style: strokeStyle)
                context.fill(Path(ellipseIn: CGRect(x: w * 0.46, y: h * 0.66, width: w * 0.08, height: w * 0.08)), with: .color(ink))

            default:
                // Bút máy / tập viết nền xanh trời nhạt
                let nib = Path { p in
                    p.move(to: CGPoint(x: w * 0.24, y: h * 0.78))
                    p.addLine(to: CGPoint(x: w * 0.32, y: h * 0.48))
                    p.addLine(to: CGPoint(x: w * 0.68, y: h * 0.16))
                    p.addLine(to: CGPoint(x: w * 0.84, y: h * 0.32))
                    p.addLine(to: CGPoint(x: w * 0.52, y: h * 0.68))
                    p.closeSubpath()
                }
                context.fill(nib, with: .color(accent.opacity(0.65)))
                context.stroke(nib, with: .color(ink), style: strokeStyle)

                var baseline = Path()
                baseline.move(to: CGPoint(x: w * 0.18, y: h * 0.84))
                baseline.addLine(to: CGPoint(x: w * 0.82, y: h * 0.84))
                context.stroke(baseline, with: .color(ink), style: strokeStyle)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Thanh tiến độ xanh bạc hà #8DE2B8

/// Thanh tiến độ mỏng hiển thị trên thẻ nền mực đậm "Học tiếp cùng cô".
struct LessonProgressBar: View {
    let ratio: Double

    private var clamped: Double {
        max(0, min(1, ratio))
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(AppTheme.textSecondary.opacity(0.55))
                Capsule()
                    .fill(AppTheme.mint)
                    .frame(width: max(0, geo.size.width * clamped))
            }
        }
        .frame(height: 8)
    }
}

// MARK: - Minh họa 2 băng giấy phân số 1/2 = 2/4 ở khung video màn Chi tiết bài học

/// Minh họa trực quan hai băng giấy bằng nhau (`1/2` và `2/4`) dành cho môn Toán,
/// hoặc biểu tượng nét mực gọn gàng cho các môn còn lại.
struct LessonHeroDiagramView: View {
    let subjectId: String

    var body: some View {
        if subjectId == "math" {
            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    fractionStrip(parts: 2, filledParts: 1, fill: AppTheme.blushPink)
                    Text("1/2")
                        .font(AppFont.display(16, weight: .bold))
                        .foregroundColor(AppTheme.inkNavy)
                        .frame(width: 34, alignment: .trailing)
                }

                HStack(spacing: 10) {
                    fractionStrip(parts: 4, filledParts: 2, fill: AppTheme.mint)
                    Text("2/4")
                        .font(AppFont.display(16, weight: .bold))
                        .foregroundColor(AppTheme.inkNavy)
                        .frame(width: 34, alignment: .trailing)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.radiusMedium, style: .continuous)
                    .fill(Color.white.opacity(0.92))
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.radiusMedium, style: .continuous)
                    .stroke(AppTheme.inkNavy, lineWidth: 1.5)
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Minh họa hai băng giấy bằng nhau: một phần hai bằng hai phần tư")
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.radiusLarge, style: .continuous)
                    .fill(Color.white.opacity(0.92))
                    .frame(width: 84, height: 84)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.radiusLarge, style: .continuous)
                            .stroke(AppTheme.inkNavy, lineWidth: 1.5)
                    )
                SubjectIllustrationView(subjectId: subjectId, size: 52)
            }
        }
    }

    private func fractionStrip(parts: Int, filledParts: Int, fill: Color) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<parts, id: \.self) { index in
                Rectangle()
                    .fill(index < filledParts ? fill : Color.white)
                    .overlay(
                        Rectangle()
                            .stroke(AppTheme.inkNavy, lineWidth: 1.5)
                    )
            }
        }
        .frame(width: 176, height: 28)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(AppTheme.inkNavy, lineWidth: 1.5)
        )
    }
}

// MARK: - Nhúng video YouTube chính thức bằng WKWebView

/// Trình phát YouTube nhúng chính thức qua `youtube-nocookie.com/embed/`.
/// Chỉ sử dụng khi bài học có `youtubeVideoId` thật và `youtubeStatus == .embeddable`.
struct YouTubeEmbedView: UIViewRepresentable {
    let videoId: String

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.isScrollEnabled = false
        webView.backgroundColor = .black
        webView.isOpaque = false
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        let safeId = videoId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !safeId.isEmpty,
              let url = URL(string: "https://www.youtube-nocookie.com/embed/\(safeId)?rel=0&modestbranding=1") else {
            return
        }
        if uiView.url != url {
            uiView.load(URLRequest(url: url))
        }
    }
}

// MARK: - Trình xem trước tệp PDF bằng PDFKit (tạo PDF thật từ nội dung bài học)

/// Dữ liệu đầu vào khi mở sheet xem tài liệu PDF.
struct DocumentPreviewItem: Identifiable {
    let id: String
    let title: String
    let fileSize: String
    let allowDownload: Bool
    let pages: [PDFPageContent]
}

/// Tạo PDF thật từ mảng `PDFPageContent` và hiển thị bằng `PDFKit.PDFView`.
struct PDFOutlineSheetView: View {
    let item: DocumentPreviewItem
    let isDownloaded: Bool
    let onDownloaded: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var pdfData: Data?
    @State private var loadError: String?

    var body: some View {
        NavigationStack {
            Group {
                if let loadError {
                    VStack(spacing: 14) {
                        Image(systemName: "doc.badge.exclamationmark")
                            .font(.system(size: 38))
                            .foregroundColor(AppTheme.textSecondary)
                        Text(loadError)
                            .font(AppFont.body(15))
                            .foregroundColor(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                        Button("Thử lại") {
                            generatePDF()
                        }
                        .font(AppFont.display(14, weight: .bold))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(AppTheme.cardDark))
                        .foregroundColor(.white)
                    }
                    .padding(24)
                } else if let pdfData {
                    NativePDFKitView(data: pdfData)
                } else {
                    ProgressView("Đang tạo tài liệu PDF...")
                }
            }
            .background(AppTheme.background)
            .navigationTitle(item.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Đóng") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    if item.allowDownload, let pdfData, let tempURL = saveTempPDF(data: pdfData) {
                        ShareLink(item: tempURL) {
                            Image(systemName: isDownloaded ? "checkmark.circle.fill" : "square.and.arrow.down")
                        }
                        .simultaneousGesture(TapGesture().onEnded { onDownloaded() })
                    }
                }
            }
            .onAppear {
                if pdfData == nil {
                    generatePDF()
                }
            }
        }
    }

    private func generatePDF() {
        loadError = nil
        let sourcePages = item.pages.isEmpty
            ? [
                PDFPageContent(
                    pageNumber: 1,
                    heading: item.title,
                    paragraphs: ["Nội dung xem trước minh họa cho tệp đính kèm (\(item.fileSize))."],
                    callout: nil
                )
            ]
            : item.pages

        let pageBounds = CGRect(x: 0, y: 0, width: 595, height: 842) // Khổ A4 tiêu chuẩn
        let renderer = UIGraphicsPDFRenderer(bounds: pageBounds)
        let data = renderer.pdfData { ctx in
            for page in sourcePages {
                ctx.beginPage()
                var y: CGFloat = 56

                let titleAttr: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 22, weight: .bold),
                    .foregroundColor: UIColor(hex: "#27293F")
                ]
                let headingRect = CGRect(x: 44, y: y, width: pageBounds.width - 88, height: 60)
                page.heading.draw(in: headingRect, withAttributes: titleAttr)
                y += 58

                let bodyAttr: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 15, weight: .regular),
                    .foregroundColor: UIColor(hex: "#27293F")
                ]
                for paragraph in page.paragraphs {
                    let rect = CGRect(x: 44, y: y, width: pageBounds.width - 88, height: 90)
                    paragraph.draw(in: rect, withAttributes: bodyAttr)
                    y += 52
                }

                if let callout = page.callout {
                    let box = CGRect(x: 44, y: y + 12, width: pageBounds.width - 88, height: 54)
                    UIColor(hex: "#FCECEE").setFill()
                    UIBezierPath(roundedRect: box, cornerRadius: 10).fill()

                    let calloutAttr: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
                        .foregroundColor: UIColor(hex: "#27293F")
                    ]
                    callout.draw(in: box.insetBy(dx: 14, dy: 14), withAttributes: calloutAttr)
                }

                let footerAttr: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 11, weight: .medium),
                    .foregroundColor: UIColor(hex: "#5A5D72")
                ]
                let footer = "Học cùng cô · Trang \(page.pageNumber)"
                footer.draw(at: CGPoint(x: 44, y: pageBounds.height - 44), withAttributes: footerAttr)
            }
        }

        if data.isEmpty {
            loadError = "Không thể tạo bản xem trước PDF."
        } else {
            pdfData = data
        }
    }

    private func saveTempPDF(data: Data) -> URL? {
        let safeName = item.title.replacingOccurrences(of: "/", with: "-")
        let fileName = safeName.lowercased().hasSuffix(".pdf") ? safeName : "\(safeName).pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}

/// Khung bọc `PDFKit.PDFView` để dùng trực tiếp trong SwiftUI.
private struct NativePDFKitView: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.document = PDFDocument(data: data)
        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document == nil {
            uiView.document = PDFDocument(data: data)
        }
    }
}
