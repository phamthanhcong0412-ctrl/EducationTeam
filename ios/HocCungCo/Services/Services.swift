import AVFoundation
import Foundation
import PDFKit
import UIKit

/// Generates a genuine local multi-page PDF document using UIGraphicsPDFRenderer
/// so the iOS Simulator demo always has a real offline-readable PDF for PDFKit.
public enum SamplePDFGenerator {
    public static func ensureSamplePDF(documentId: String, title: String) throws -> URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("HocCungCoDocs", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let targetURL = dir.appendingPathComponent("\(documentId).pdf")
        if FileManager.default.fileExists(atPath: targetURL.path) {
            return targetURL
        }

        let bounds = CGRect(x: 0, y: 0, width: 595, height: 842) // A4
        let renderer = UIGraphicsPDFRenderer(bounds: bounds)
        try renderer.writePDF(to: targetURL) { ctx in
            let pages: [(String, String)] = [
                (
                    title,
                    "Tài liệu minh họa phục vụ bản demo ứng dụng Học cùng cô (iOS SwiftUI + PDFKit).\n\n1. Ghi nhớ trọng tâm:\n- Đọc kỹ mục tiêu bài học trước khi làm bài tập.\n- Ghi chép lại công thức hoặc ví dụ quan trọng vào vở.\n- Hoàn thành bài luyện tập để kiểm tra mức độ hiểu bài."
                ),
                (
                    "Trang 2 — Bài tập tự luyện minh họa",
                    "Bài 1: Thực hành đặt tính và kiểm tra lại kết quả từng bước.\nBài 2: Đọc kỹ đơn vị đo trước khi viết đáp số.\n\nGhi chú: Tài liệu có thể đọc offline khi đã lưu vào mục Đã tải."
                )
            ]

            for (idx, page) in pages.enumerated() {
                ctx.beginPage()
                let titleAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 20),
                    .foregroundColor: UIColor(red: 0.125, green: 0.149, blue: 0.251, alpha: 1)
                ]
                let bodyAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 15),
                    .foregroundColor: UIColor.darkGray
                ]
                page.0.draw(in: CGRect(x: 44, y: 56, width: 507, height: 60), withAttributes: titleAttrs)
                page.1.draw(in: CGRect(x: 44, y: 132, width: 507, height: 600), withAttributes: bodyAttrs)

                let footer = "Học cùng cô · Trang \(idx + 1)/\(pages.count)"
                footer.draw(at: CGPoint(x: 44, y: 790), withAttributes: [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: UIColor.gray])
            }
        }
        return targetURL
    }
}

/// Strictly user-triggered Vietnamese speech guidance for Grades 1–2 (never autoplays).
@MainActor
public final class SpeechGuideService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    @Published public var isSpeaking: Bool = false

    public override init() {
        super.init()
        synthesizer.delegate = self
    }

    public func toggleSpeak(text: String, soundEnabled: Bool) {
        guard soundEnabled else { return }
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
            isSpeaking = false
            return
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "vi-VN")
        utterance.rate = 0.48
        isSpeaking = true
        synthesizer.speak(utterance)
    }

    public func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
    }

    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = false }
    }
}
