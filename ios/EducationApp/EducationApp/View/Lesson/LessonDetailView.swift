import SwiftUI

/// Màn 3: Chi tiết bài học (tham chiếu trực tiếp Stitch `ChiTietBaiHoc.html`).
/// - Thanh trên cùng cố định: Quay lại, bộ đếm `Bài XX / YY`, Lưu bài.
/// - Khung video 16:9 nền hồng nhạt `#FCECEE` kèm minh họa 2 băng giấy (chỉ nhúng YouTube khi có `videoId` thật).
/// - 3 mục: `Nội dung` | `Đề cương` | `Luyện tập`.
/// - Nút "Đánh dấu đã học" tách riêng khỏi thao tác mở bài + chuyển Bài trước / Bài tiếp theo.
struct LessonDetailView: View {
    @EnvironmentObject private var store: LearningStore

    let lessonId: String
    let onBack: () -> Void
    let onNavigateLesson: (String) -> Void

    @State private var activeTab: LessonTab = .content
    @State private var embedStarted: Bool = false
    @State private var selectedAnswers: [String: Int] = [:]
    @State private var previewDoc: DocumentPreviewItem?

    private var lesson: Lesson? {
        guard let found = store.lesson(for: lessonId), AccessControl.isAccessible(found) else {
            return nil
        }
        return found
    }

    var body: some View {
        Group {
            if let lesson {
                lessonScaffold(lesson: lesson)
            } else {
                VStack(spacing: 16) {
                    Text("Bài giảng không khả dụng")
                        .font(AppFont.display(18, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Button("Quay lại", action: onBack)
                        .font(AppFont.display(14, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(AppTheme.inkNavy))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AppTheme.background.ignoresSafeArea())
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $previewDoc) { item in
            PDFOutlineSheetView(
                item: item,
                isDownloaded: store.downloadedAttachmentIds.contains(item.id),
                onDownloaded: { store.markAttachmentDownloaded(item.id) }
            )
        }
        .onAppear {
            store.markOpened(lessonId)
        }
        .onChange(of: lessonId) { newId in
            // Đặt lại trạng thái tạm khi chuyển sang bài trước / bài tiếp theo
            activeTab = .content
            embedStarted = false
            selectedAnswers = [:]
            store.markOpened(newId)
        }
    }

    private func lessonScaffold(lesson: Lesson) -> some View {
        let teacher = store.teacher(for: lesson.teacherId)
        let subject = store.subject(for: lesson.subjectId)
        let outline = store.outline(for: lesson.outlineId)
        let isSaved = store.savedLessonIds.contains(lesson.id)
        let isDone = store.progressMap[lesson.id]?.isCompleted == true

        let siblings = store.accessibleLessons(in: lesson.courseId)
        let currentIdx = siblings.firstIndex { $0.id == lesson.id } ?? 0
        let prevLesson = currentIdx > 0 ? siblings[currentIdx - 1] : nil
        let nextLesson = currentIdx < siblings.count - 1 ? siblings[currentIdx + 1] : nil
        let counterLabel = "Bài \(LearningHelpers.paddedNumber(currentIdx + 1)) / \(LearningHelpers.paddedNumber(max(1, siblings.count)))"

        return VStack(spacing: 0) {
            // Thanh điều hướng cố định phía trên
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(AppTheme.surfaceLow))
                }
                .accessibilityLabel("Quay lại")

                Spacer()

                Text(counterLabel)
                    .font(AppFont.display(13, weight: .semibold))
                    .foregroundColor(AppTheme.textSecondary)
                    .monospacedDigit()

                Spacer()

                Button {
                    store.toggleSaved(lesson.id)
                } label: {
                    Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(isSaved ? AppTheme.textPrimary : AppTheme.textSecondary)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(isSaved ? AppTheme.mathTint : AppTheme.surfaceLow))
                }
                .accessibilityLabel(isSaved ? "Bỏ lưu bài" : "Lưu bài")
            }
            .padding(.horizontal, AppTheme.pageMargin)
            .padding(.vertical, 12)
            .background(AppTheme.background)
            .overlay(alignment: .bottom) {
                Divider().background(AppTheme.hairline)
            }

            // Nội dung cuộn chính
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    if lesson.youtubeStatus != .none {
                        videoFrame(lesson: lesson)
                    }

                    // Tiêu đề bài học & tên cô
                    VStack(alignment: .leading, spacing: 12) {
                        Text(lesson.title)
                            .font(AppFont.display(24, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)

                        if let teacher {
                            HStack(spacing: 10) {
                                InitialsAvatarView(name: teacher.name, size: 32)
                                Text("\(teacher.name) · \(subject?.name ?? "") lớp \(lesson.gradeId)")
                                    .font(AppFont.body(14))
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                        }
                    }

                    // Thanh chuyển 3 mục: Nội dung | Đề cương | Luyện tập
                    tabSwitcher

                    // Nội dung theo tab đang chọn
                    switch activeTab {
                    case .content:
                        contentTabView(lesson: lesson)
                    case .outline:
                        outlineTabView(outline: outline)
                    case .practice:
                        practiceTabView(lesson: lesson)
                    }

                    // CTA "Đánh dấu đã học" + Bài trước / Bài tiếp theo
                    VStack(spacing: 16) {
                        Divider().background(AppTheme.hairline)

                        Button {
                            store.toggleCompleted(lesson.id)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 15, weight: .bold))
                                Text(isDone ? "Đã học bài này" : "Đánh dấu đã học")
                                    .font(AppFont.display(15, weight: .bold))
                            }
                            .foregroundColor(isDone ? AppTheme.textPrimary : .white)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(
                                RoundedRectangle(cornerRadius: AppTheme.radiusDefault, style: .continuous)
                                    .fill(isDone ? AppTheme.mathTint : AppTheme.cardDark)
                            )
                        }

                        HStack {
                            if let prevLesson {
                                Button {
                                    onNavigateLesson(prevLesson.id)
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "chevron.left")
                                            .font(.system(size: 12, weight: .bold))
                                        Text("Bài trước")
                                            .font(AppFont.display(13, weight: .semibold))
                                    }
                                    .foregroundColor(AppTheme.textPrimary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 9)
                                    .background(Capsule().fill(AppTheme.surfaceLow))
                                }
                            }

                            Spacer()

                            if let nextLesson {
                                Button {
                                    onNavigateLesson(nextLesson.id)
                                } label: {
                                    HStack(spacing: 4) {
                                        Text("Bài tiếp theo")
                                            .font(AppFont.display(13, weight: .semibold))
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 12, weight: .bold))
                                    }
                                    .foregroundColor(AppTheme.textPrimary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 9)
                                    .background(Capsule().fill(AppTheme.surfaceLow))
                                }
                            }
                        }
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, AppTheme.pageMargin)
                .padding(.vertical, 20)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
    }

    // MARK: - Khung video 16:9

    private func videoFrame(lesson: Lesson) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.radiusLarge, style: .continuous)
                .fill(AppTheme.mathTint)

            if embedStarted, lesson.youtubeStatus == .embeddable, let videoId = lesson.youtubeVideoId {
                YouTubeEmbedView(videoId: videoId)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radiusLarge, style: .continuous))
            } else {
                VStack(spacing: 12) {
                    LessonHeroDiagramView(subjectId: lesson.subjectId)

                    if lesson.youtubeStatus == .embeddable, lesson.youtubeVideoId != nil {
                        Button {
                            embedStarted = true
                            store.recordVideoProgress(lesson.id, ratio: 0.25)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 12))
                                Text("Xem bài giảng (\(lesson.durationLabel))")
                                    .font(AppFont.display(13, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: AppTheme.radiusDefault, style: .continuous)
                                    .fill(AppTheme.inkNavy)
                            )
                        }
                    } else {
                        VStack(spacing: 4) {
                            HStack(spacing: 8) {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 12))
                                Text("Xem bài giảng (\(lesson.durationLabel))")
                                    .font(AppFont.display(13, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: AppTheme.radiusDefault, style: .continuous)
                                    .fill(AppTheme.inkNavy)
                            )

                            if let note = lesson.youtubeNote {
                                Text(note)
                                    .font(AppFont.body(11))
                                    .foregroundColor(AppTheme.textSecondary)
                                    .multilineTextAlignment(.center)
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
        .aspectRatio(16.0 / 9.0, contentMode: .fit)
    }

    // MARK: - Thanh chuyển 3 mục

    private var tabSwitcher: some View {
        HStack(spacing: 4) {
            ForEach(LessonTab.allCases) { tab in
                let active = activeTab == tab
                Button {
                    withAnimation(.easeOut(duration: 0.12)) {
                        activeTab = tab
                    }
                } label: {
                    Text(tab.title)
                        .font(AppFont.display(13, weight: .semibold))
                        .foregroundColor(active ? AppTheme.textPrimary : AppTheme.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(
                            RoundedRectangle(cornerRadius: AppTheme.radiusSmall, style: .continuous)
                                .fill(active ? AppTheme.background : Color.clear)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.radiusDefault, style: .continuous)
                .fill(AppTheme.surfaceLow)
        )
    }

    // MARK: - Tab 1: Nội dung (trang đọc thoáng + tệp đính kèm)

    private func contentTabView(lesson: Lesson) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 14) {
                Text("1. Kiến thức chính")
                    .font(AppFont.display(20, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)

                Text(lesson.summary)
                    .font(AppFont.body(16))
                    .foregroundColor(AppTheme.textPrimary)
                    .lineSpacing(5)

                if let detail = lesson.detailParagraph {
                    Text(detail)
                        .font(AppFont.body(16))
                        .foregroundColor(AppTheme.textPrimary)
                        .lineSpacing(5)
                }

                if let takeaway = lesson.keyTakeaway {
                    HStack(alignment: .top, spacing: 12) {
                        Rectangle()
                            .fill(AppTheme.textPrimary)
                            .frame(width: 2)
                        (Text("Ghi nhớ: ").bold() + Text(takeaway))
                            .font(AppFont.body(14))
                            .foregroundColor(AppTheme.textPrimary)
                            .lineSpacing(4)
                    }
                    .padding(.vertical, 2)
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Tệp đính kèm")
                    .font(AppFont.display(17, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)

                if lesson.attachments.isEmpty {
                    Divider().background(AppTheme.hairline)
                    Text("Bài học này chưa có tệp đính kèm thêm.")
                        .font(AppFont.body(14))
                        .foregroundColor(AppTheme.textSecondary)
                        .padding(.vertical, 4)
                } else {
                    VStack(spacing: 0) {
                        Divider().background(AppTheme.hairline)
                        ForEach(lesson.attachments) { att in
                            HStack(spacing: 12) {
                                Image(systemName: "paperclip")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(AppTheme.textPrimary)
                                    .frame(width: 36, height: 36)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppTheme.radiusSmall, style: .continuous)
                                            .fill(AppTheme.surfaceLow)
                                    )

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(att.title)
                                        .font(AppFont.body(14))
                                        .foregroundColor(AppTheme.textPrimary)
                                        .lineLimit(1)
                                    Text("PDF · \(att.fileSize)")
                                        .font(AppFont.body(12, weight: .semibold))
                                        .foregroundColor(AppTheme.textSecondary)
                                }

                                Spacer()

                                Button("Mở") {
                                    previewDoc = DocumentPreviewItem(
                                        id: att.id,
                                        title: att.title,
                                        fileSize: att.fileSize,
                                        allowDownload: att.allowDownload,
                                        pages: att.pages
                                    )
                                }
                                .font(AppFont.display(13, weight: .semibold))
                                .foregroundColor(AppTheme.textPrimary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(AppTheme.mathTint))
                            }
                            .padding(.vertical, 12)
                            Divider().background(AppTheme.hairline)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Tab 2: Đề cương

    private func outlineTabView(outline: Outline?) -> some View {
        Group {
            if let outline, outline.format != .none {
                if outline.format == .structured {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(outline.sections.enumerated()), id: \.element.id) { idx, section in
                            HStack(alignment: .top, spacing: 12) {
                                Text(LearningHelpers.paddedNumber(idx + 1))
                                    .font(AppFont.display(13, weight: .semibold))
                                    .foregroundColor(AppTheme.textPrimary)
                                    .monospacedDigit()
                                    .padding(.top, 2)

                                VStack(alignment: .leading, spacing: 6) {
                                    Text(section.heading)
                                        .font(AppFont.body(16, weight: .medium))
                                        .foregroundColor(AppTheme.textPrimary)

                                    ForEach(section.bullets, id: \.self) { bullet in
                                        Text("• \(bullet)")
                                            .font(AppFont.body(14))
                                            .foregroundColor(AppTheme.textSecondary)
                                    }

                                    if let example = section.example {
                                        Text("Ví dụ: \(example)")
                                            .font(AppFont.body(13))
                                            .foregroundColor(AppTheme.textPrimary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(
                                                RoundedRectangle(cornerRadius: AppTheme.radiusSmall, style: .continuous)
                                                    .fill(AppTheme.surfaceLow)
                                            )
                                    }
                                }
                            }
                            .padding(.vertical, 12)
                            if idx < outline.sections.count - 1 {
                                Divider().background(AppTheme.hairline)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 0) {
                        Divider().background(AppTheme.hairline)
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(outline.title)
                                    .font(AppFont.display(15, weight: .bold))
                                    .foregroundColor(AppTheme.textPrimary)
                                Text("PDF · \(outline.fileSize ?? "PDF")")
                                    .font(AppFont.body(12))
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                            Spacer()
                            Button("Mở PDF") {
                                previewDoc = DocumentPreviewItem(
                                    id: outline.id,
                                    title: outline.title,
                                    fileSize: outline.fileSize ?? "PDF",
                                    allowDownload: outline.allowDownload,
                                    pages: outline.pdfPages
                                )
                            }
                            .font(AppFont.display(13, weight: .semibold))
                            .foregroundColor(AppTheme.inkNavy)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(AppTheme.mathTint))
                        }
                        .padding(.vertical, 14)
                        Divider().background(AppTheme.hairline)
                    }
                }
            } else {
                Text("Cô giáo chưa cập nhật đề cương cho bài học này.")
                    .font(AppFont.body(14))
                    .foregroundColor(AppTheme.textSecondary)
                    .padding(.vertical, 8)
            }
        }
    }

    // MARK: - Tab 3: Luyện tập (lưới trắc nghiệm 2x2)

    private func practiceTabView(lesson: Lesson) -> some View {
        let columns = [
            GridItem(.flexible(), spacing: 10),
            GridItem(.flexible(), spacing: 10)
        ]

        return VStack(alignment: .leading, spacing: 20) {
            if lesson.exercises.isEmpty {
                Text("Bài học này chưa có câu hỏi luyện tập. Con cứ đọc kỹ tóm tắt rồi đánh dấu đã học nhé.")
                    .font(AppFont.body(14))
                    .foregroundColor(AppTheme.textSecondary)
                    .padding(.vertical, 8)
            } else {
                ForEach(Array(lesson.exercises.enumerated()), id: \.element.id) { idx, exercise in
                    let chosen = selectedAnswers[exercise.id]
                    let isCorrect = chosen == exercise.correctIndex

                    VStack(alignment: .leading, spacing: 12) {
                        (Text("Câu \(idx + 1): ").bold() + Text(exercise.question))
                            .font(AppFont.body(16))
                            .foregroundColor(AppTheme.textPrimary)

                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(Array(exercise.options.enumerated()), id: \.offset) { optIdx, option in
                                let picked = chosen == optIdx
                                let rightOpt = optIdx == exercise.correctIndex

                                Button {
                                    selectedAnswers[exercise.id] = optIdx
                                } label: {
                                    Text(option)
                                        .font(AppFont.display(15, weight: .bold))
                                        .foregroundColor(AppTheme.textPrimary)
                                        .frame(maxWidth: .infinity, minHeight: 48)
                                        .background(
                                            RoundedRectangle(cornerRadius: AppTheme.radiusMedium, style: .continuous)
                                                .fill(
                                                    picked
                                                        ? (rightOpt ? AppTheme.mathTint : AppTheme.vietnameseTint)
                                                        : AppTheme.surfaceLow
                                                )
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: AppTheme.radiusMedium, style: .continuous)
                                                        .stroke(
                                                            picked
                                                                ? (rightOpt ? AppTheme.textPrimary : AppTheme.blushPink)
                                                                : AppTheme.hairline,
                                                            lineWidth: 1.5
                                                        )
                                                )
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if chosen != nil {
                            Text("\(isCorrect ? "Chính xác! " : "Chưa đúng rồi. ")\(exercise.explanation)")
                                .font(AppFont.body(14))
                                .foregroundColor(isCorrect ? AppTheme.success : AppTheme.warning)
                        }
                    }
                }
            }
        }
    }
}
