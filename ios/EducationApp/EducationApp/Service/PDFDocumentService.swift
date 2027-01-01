import Foundation
import PDFKit
import UIKit

/// Generates genuine multi-page offline PDF files via UIGraphicsPDFRenderer for native PDFKit viewing.
enum PDFDocumentService {
    static func ensureSamplePDF(documentId: String, title: String) throws -> URL {
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("EducationAppDocs", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let targetURL = directory.appendingPathComponent("\(documentId).pdf")
        if FileManager.default.fileExists(atPath: targetURL.path) {
            return targetURL
        }

        let bounds = CGRect(x: 0, y: 0, width: 595, height: 842)
        let renderer = UIGraphicsPDFRenderer(bounds: bounds)
        try renderer.writePDF(to: targetURL) { context in
            let pages: [(String, String)] = [
                (
                    title,
                    "Tài liệu minh họa phục vụ bản demo ứng dụng Học cùng cô (UIKit + XIB + PDFKit).\n\n1. Ghi nhớ trọng tâm:\n- Đọc kỹ mục tiêu bài học trước khi làm bài tập.\n- Ghi chép lại công thức hoặc ví dụ quan trọng vào vở.\n- Hoàn thành bài luyện tập để kiểm tra mức độ hiểu bài."
                ),
                (
                    "Trang 2 — Bài tập tự luyện minh họa",
                    "Bài 1: Thực hành đặt tính và kiểm tra lại kết quả từng bước.\nBài 2: Đọc kỹ đơn vị đo trước khi viết đáp số.\n\nGhi chú: Tài liệu có thể đọc offline khi đã lưu vào mục Đã tải."
                )
            ]

            for (index, page) in pages.enumerated() {
                context.beginPage()
                let titleAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 20),
                    .foregroundColor: UIColor(hex: 0x202640)
                ]
                let bodyAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 15),
                    .foregroundColor: UIColor.darkGray
                ]
                page.0.draw(in: CGRect(x: 44, y: 56, width: 507, height: 60), withAttributes: titleAttributes)
                page.1.draw(in: CGRect(x: 44, y: 132, width: 507, height: 600), withAttributes: bodyAttributes)

                let footer = "Học cùng cô · Trang \(index + 1)/\(pages.count)"
                footer.draw(
                    at: CGPoint(x: 44, y: 790),
                    withAttributes: [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: UIColor.gray]
                )
            }
        }
        return targetURL
    }
}
