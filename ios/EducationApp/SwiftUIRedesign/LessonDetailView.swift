import SwiftUI
import WebKit
import PDFKit

public enum LessonSegment: String, CaseIterable {
    case content = "Nội dung"
    case outline = "Đề cương"
    case exercise = "Luyện tập"
}

public struct LessonDetailView: View {
    @ObservedObject var store: LearningStore
    public let lessonId: String
    @Binding var path: NavigationPath

    @State private var selectedSegment: LessonSegment = .content
    @State private var selectedPdfOutline: Outline?
    @State private var selectedAnswers: [String: Int] = [:]
    @Environment(\.dismiss) private var dismiss

    public init(store: LearningStore, lessonId: String, path: Binding<NavigationPath>) {
        self.store = store
        self.lessonId = lessonId
        self._path = path
    }

    private var lesson: Lesson? {
        store.accessibleLessons().first(where: { $0.id == lessonId })
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Sticky Header matching Stitch ChiTietBaiHoc.html
            if let lesson {
                let siblings = store.accessibleLessons()
                    .filter { $0.courseId == lesson.courseId }
                    .sorted { $0.order < $1.order }
                let idx = (siblings.firstIndex(where: { $0.id == lesson.id }) ?? 0) + 1
                let counter = String(format: "Bài %02d / %02d", idx, max(1, siblings.count))
                let saved = store.savedLessonIds.contains(lesson.id)

                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(AppColor.textPrimary)
                            .frame(width: 36, height: 36)
                            .background(AppColor.surfaceLow)
                            .clipShape(Circle())
                    }

                    Spacer()

                    Text(counter)
                        .font(.system(.footnote, design: .rounded).weight(.semibold))
                        .monospacedDigit()
                        .foregroundColor(AppColor.textSecondary)

                    Spacer()

                    Button {
                        store.toggleSave(lessonId: lesson.id)
                    } label: {
                        Image(systemName: saved ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(saved ? AppColor.primary : AppColor.textSecondary)
                            .frame(width: 36, height: 36)
                            .background(saved ? AppColor.blushTint : AppColor.surfaceLow)
                            .clipShape(Circle())
                    }
                    .accessibilityLabel(saved ? "Bỏ lưu bài" : "Lưu bài")
                }
                .padding(.horizontal, AppSpacing.page)
                .padding(.vertical, 12)
                .background(AppColor.background)
                .overlay(alignment: .bottom) {
                    Divider().overlay(AppColor.hairline)
                }
            }

            ScrollView {
                if let lesson {
                    let teacher = store.catalog.teachers.first(where: { $0.id == lesson.teacherId })
                    let subject = store.catalog.subjects.first(where: { $0.id == lesson.subjectId })
                    let outline = lesson.outlineId.flatMap { store.catalog.outlines[$0] }
                    let isCompleted = store.progressMap[lesson.id]?.isCompleted == true

                    let siblings = store.accessibleLessons()
                        .filter { $0.courseId == lesson.courseId }
                        .sorted { $0.order < $1.order }
                    let currentIdx = siblings.firstIndex(where: { $0.id == lesson.id }) ?? 0
                    let prevLesson = currentIdx > 0 ? siblings[currentIdx - 1] : nil
                    let nextLesson = currentIdx < siblings.count - 1 ? siblings[currentIdx + 1] : nil

                    VStack(alignment: .leading, spacing: 24) {
                        // 16:9 Video Area on Blush Tint Frame
                        if lesson.youtubeStatus != .none {
                            YouTubeEmbedCardView(
                                lesson: lesson,
                                isOffline: store.isOffline,
                                onStartWatch: { store.recordVideoWatch(lessonId: lesson.id, progress: 0.25) }
                            )
                        }

                        // Title & Teacher
                        VStack(alignment: .leading, spacing: 10) {
                            Text(lesson.title)
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(AppColor.textPrimary)

                            if let teacher {
                                HStack(spacing: 10) {
                                    InitialsAvatarView(name: teacher.name, size: 32)
                                    Text("\(teacher.name) · \(subject?.name ?? "") lớp \(lesson.gradeId)")
                                        .font(.subheadline)
                                        .foregroundColor(AppColor.textSecondary)
                                }
                            }
                        }

                        // Soft Gray Pill Tab Bar
                        HStack(spacing: 4) {
                            ForEach(LessonSegment.allCases, id: \.self) { tab in
                                let active = selectedSegment == tab
                                Button {
                                    selectedSegment = tab
                                } label: {
                                    Text(tab.rawValue)
                                        .font(.system(.footnote, design: .rounded).weight(.semibold))
                                        .foregroundColor(active ? AppColor.primary : AppColor.textSecondary)
                                        .frame(maxWidth: .infinity, minHeight: 38)
                                        .background(active ? AppColor.surface : Color.clear)
                                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(4)
                        .background(AppColor.surfaceLow)
                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.control, style: .continuous))

                        // Panel Body
                        switch selectedSegment {
                        case .content:
                            contentSegment(lesson: lesson)
                        case .outline:
                            outlineSegment(outline: outline)
                        case .exercise:
                            exerciseSegment(exercises: lesson.exercises)
                        }

                        // Bottom Action Area
                        VStack(spacing: 16) {
                            Divider().overlay(AppColor.hairline)

                            Button {
                                store.toggleCompleted(lessonId: lesson.id)
                            } label: {
                                Label(
                                    isCompleted ? "Đã học bài này" : "Đánh dấu đã học",
                                    systemImage: "checkmark"
                                )
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                                .foregroundColor(isCompleted ? AppColor.primary : .white)
                                .frame(maxWidth: .infinity, minHeight: 50)
                                .background(isCompleted ? AppColor.blushTint : AppColor.inkCard)
                                .clipShape(RoundedRectangle(cornerRadius: AppRadius.control, style: .continuous))
                            }

                            HStack {
                                if let prevLesson {
                                    Button {
                                        path.append(HomeRoute.lesson(prevLesson.id))
                                    } label: {
                                        Label("Bài trước", systemImage: "chevron.left")
                                            .font(.footnote.weight(.semibold))
                                            .foregroundColor(AppColor.textPrimary)
                                            .padding(.horizontal, 14)
                                            .frame(minHeight: 38)
                                            .background(AppColor.surfaceLow)
                                            .clipShape(Capsule())
                                    }
                                }
                                Spacer()
                                if let nextLesson {
                                    Button {
                                        path.append(HomeRoute.lesson(nextLesson.id))
                                    } label: {
                                        HStack(spacing: 4) {
                                            Text("Bài tiếp theo")
                                            Image(systemName: "chevron.right")
                                        }
                                        .font(.footnote.weight(.semibold))
                                        .foregroundColor(AppColor.textPrimary)
                                        .padding(.horizontal, 14)
                                        .frame(minHeight: 38)
                                        .background(AppColor.surfaceLow)
                                        .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    }
                    .padding(AppSpacing.page)
                } else {
                    EditorialEmptyStateView(
                        systemImage: "lock.doc",
                        title: "Bài giảng không khả dụng",
                        message: "Bài giảng có thể đã bị gỡ hoặc yêu cầu tham gia nhóm học của cô."
                    )
                    .padding(AppSpacing.page)
                }
            }
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationBarHidden(true)
        .sheet(item: $selectedPdfOutline) { outline in
            PDFOutlineSheetView(outline: outline)
        }
    }

    private func contentSegment(lesson: Lesson) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Text("1. Tóm tắt kiến thức")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(AppColor.textPrimary)

                Text(lesson.summary)
                    .font(.body)
                    .foregroundColor(AppColor.textPrimary)
                    .lineSpacing(4)

                if !lesson.objectives.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Ghi nhớ & mục tiêu:")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AppColor.textPrimary)
                        ForEach(lesson.objectives, id: \.self) { obj in
                            Text("• \(obj)")
                                .font(.subheadline)
                                .foregroundColor(AppColor.textSecondary)
                        }
                    }
                    .padding(.leading, 14)
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(AppColor.primary)
                            .frame(width: 2)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Tệp đính kèm")
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundColor(AppColor.textPrimary)

                if lesson.attachments.isEmpty {
                    Text("Bài học này chưa có tệp đính kèm thêm.")
                        .font(.subheadline)
                        .foregroundColor(AppColor.textSecondary)
                        .padding(.vertical, 8)
                } else {
                    VStack(spacing: 0) {
                        Divider().overlay(AppColor.hairline)
                        ForEach(lesson.attachments) { att in
                            HStack(spacing: 12) {
                                Image(systemName: "paperclip")
                                    .foregroundColor(AppColor.primary)
                                    .frame(width: 36, height: 36)
                                    .background(AppColor.surfaceLow)
                                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(att.title)
                                        .font(.subheadline)
                                        .foregroundColor(AppColor.textPrimary)
                                    Text("PDF · \(att.fileSize)")
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(AppColor.textSecondary)
                                }
                                Spacer()
                                Text("Mở")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(AppColor.primary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .background(AppColor.blushTint)
                                    .clipShape(Capsule())
                            }
                            .padding(.vertical, 12)
                            Divider().overlay(AppColor.hairline)
                        }
                    }
                }
            }
        }
    }

    private func outlineSegment(outline: Outline?) -> some View {
        Group {
            if let outline, outline.format == .structured, !outline.sections.isEmpty {
                VStack(spacing: 0) {
                    ForEach(Array(outline.sections.enumerated()), id: \.element.id) { idx, sec in
                        HStack(alignment: .top, spacing: 12) {
                            Text(String(format: "%02d", idx + 1))
                                .font(.footnote.weight(.bold))
                                .monospacedDigit()
                                .foregroundColor(AppColor.primary)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(sec.heading)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundColor(AppColor.textPrimary)
                                ForEach(sec.bullets, id: \.self) { bullet in
                                    Text("• \(bullet)")
                                        .font(.subheadline)
                                        .foregroundColor(AppColor.textSecondary)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 12)
                        Divider().overlay(AppColor.hairline)
                    }
                }
            } else if let outline, outline.format == .pdf {
                EditorialEmptyStateView(
                    systemImage: "doc.richtext",
                    title: outline.title,
                    message: "Đề cương PDF (\(outline.fileSize ?? "PDF")).",
                    actionTitle: "Mở đọc PDF"
                ) {
                    selectedPdfOutline = outline
                }
            } else {
                EditorialEmptyStateView(
                    systemImage: "doc.text.magnifyingglass",
                    title: "Chưa có đề cương riêng",
                    message: "Cô giáo chưa cập nhật đề cương cho bài học này.",
                    actionTitle: "Xem Nội dung"
                ) {
                    selectedSegment = .content
                }
            }
        }
    }

    private func exerciseSegment(exercises: [Exercise]) -> some View {
        Group {
            if exercises.isEmpty {
                EditorialEmptyStateView(
                    systemImage: "checkmark.rectangle.stack",
                    title: "Chưa có bài luyện tập",
                    message: "Cô giáo chưa gắn câu hỏi cho bài học này.",
                    actionTitle: "Xem Nội dung"
                ) {
                    selectedSegment = .content
                }
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(Array(exercises.enumerated()), id: \.element.id) { qIdx, ex in
                        let chosen = selectedAnswers[ex.id]
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Câu \(qIdx + 1): \(ex.question)")
                                .font(.body.weight(.semibold))
                                .foregroundColor(AppColor.textPrimary)

                            let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
                            LazyVGrid(columns: columns, spacing: 10) {
                                ForEach(Array(ex.options.enumerated()), id: \.offset) { optIdx, option in
                                    let picked = chosen == optIdx
                                    let isRight = optIdx == ex.correctIndex
                                    Button {
                                        selectedAnswers[ex.id] = optIdx
                                    } label: {
                                        Text(option)
                                            .font(.subheadline.weight(.bold))
                                            .foregroundColor(AppColor.textPrimary)
                                            .frame(maxWidth: .infinity, minHeight: 46)
                                            .background(
                                                picked && isRight ? AppColor.blushTint :
                                                picked && !isRight ? AppColor.sandTint :
                                                AppColor.surfaceLow
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                                    .stroke(picked ? AppColor.primary : AppColor.hairline, lineWidth: 1)
                                            )
                                            .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }

                            if let chosen {
                                Text(chosen == ex.correctIndex ? "Chính xác! \(ex.explanation)" : "Chưa đúng rồi. \(ex.explanation)")
                                    .font(.footnote)
                                    .foregroundColor(chosen == ex.correctIndex ? AppColor.success : AppColor.warning)
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct YouTubeEmbedCardView: View {
    let lesson: Lesson
    let isOffline: Bool
    let onStartWatch: () -> Void
    @State private var userRequestedPlay = false

    var body: some View {
        ZStack {
            AppColor.blushTint

            if isOffline {
                VStack(spacing: 6) {
                    Image(systemName: "wifi.slash")
                        .font(.title3)
                        .foregroundColor(AppColor.textPrimary)
                    Text("Cần mạng để xem video YouTube")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppColor.textPrimary)
                }
                .padding()
            } else if lesson.youtubeStatus == .embeddable,
                      let videoId = lesson.youtubeVideoId,
                      !videoId.isEmpty,
                      userRequestedPlay {
                YouTubeWKWebView(videoId: videoId)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "rectangle.split.2x2.fill")
                        .font(.system(size: 38))
                        .foregroundColor(AppColor.ink)
                    Button {
                        if lesson.youtubeStatus == .embeddable, lesson.youtubeVideoId != nil {
                            userRequestedPlay = true
                            onStartWatch()
                        }
                    } label: {
                        Label(
                            lesson.youtubeStatus == .embeddable
                                ? "Xem bài giảng\(lesson.durationLabel.map { " (\($0))" } ?? "")"
                                : "Chưa gắn mã YouTube",
                            systemImage: "play.fill"
                        )
                        .font(.footnote.weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 40)
                        .background(AppColor.inkCard)
                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.control, style: .continuous))
                    }
                }
                .padding()
            }
        }
        .aspectRatio(16 / 9, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
    }
}

private struct YouTubeWKWebView: UIViewRepresentable {
    let videoId: String

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.isScrollEnabled = false
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        guard let url = URL(string: "https://www.youtube-nocookie.com/embed/\(videoId)?rel=0&modestbranding=1") else { return }
        if uiView.url != url {
            uiView.load(URLRequest(url: url))
        }
    }
}

private struct PDFOutlineSheetView: View {
    let outline: Outline
    @Environment(\.dismiss) private var dismiss
    @State private var reloadToken = UUID()

    var body: some View {
        NavigationStack {
            Group {
                if let url = outline.pdfURL {
                    PDFKitContainer(url: url).id(reloadToken)
                } else {
                    EditorialEmptyStateView(
                        systemImage: "doc.badge.exclamationmark",
                        title: "Chưa có tệp PDF đính kèm",
                        message: "Bản đề cương demo chưa gắn URL PDF từ server.",
                        actionTitle: "Thử lại"
                    ) {
                        reloadToken = UUID()
                    }
                    .padding()
                }
            }
            .navigationTitle(outline.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") { dismiss() }
                }
            }
        }
    }
}

private struct PDFKitContainer: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.document = PDFDocument(url: url)
        return pdfView
    }
    func updateUIView(_ uiView: PDFView, context: Context) {}
}
