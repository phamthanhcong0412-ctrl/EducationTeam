import SwiftUI

/// Màn 2: Bộ bài giảng (tham chiếu trực tiếp Stitch `BoBaiGiang.html`).
/// - Header nền mực xanh đậm `#27293F` gọn gàng, không dùng ảnh bìa lớn.
/// - Nút CTA màu hồng phấn `#F5B7B8` mở đúng bài đang học dở (hoặc bài đầu tiên chưa học).
/// - Danh sách chương có thể mở/thu gọn kèm số thứ tự tròn `01`, `02`, `03`...
struct CourseDetailView: View {
    @EnvironmentObject private var store: LearningStore

    let courseId: String
    let onBack: () -> Void
    let onOpenLesson: (String) -> Void

    /// Lưu trạng thái thu gọn của từng chương (mặc định mở tất cả).
    @State private var collapsedChapterIds: Set<String> = []

    private var course: Course? {
        store.course(for: courseId)
    }

    var body: some View {
        Group {
            if let course {
                contentBody(for: course)
            } else {
                VStack(spacing: 16) {
                    Text("Không tìm thấy bộ bài giảng")
                        .font(AppFont.display(18, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Button("Quay lại Trang chủ", action: onBack)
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
    }

    private func contentBody(for course: Course) -> some View {
        let teacher = store.teacher(for: course.teacherId)
        let subject = store.subject(for: course.subjectId)
        let chapters = store.catalog.chapters
            .filter { $0.courseId == course.id }
            .sorted { $0.order < $1.order }
        let accessibleLessons = store.accessibleLessons(in: course.id)
        let completedCount = accessibleLessons.filter { store.progressMap[$0.id]?.isCompleted == true }.count

        let inProgressLesson = accessibleLessons
            .filter { store.lessonStatus(for: $0.id) == .inProgress }
            .sorted {
                (store.progressMap[$0.id]?.updatedAt ?? .distantPast)
                    > (store.progressMap[$1.id]?.updatedAt ?? .distantPast)
            }
            .first

        let primaryLesson = inProgressLesson
            ?? accessibleLessons.first { store.progressMap[$0.id]?.isCompleted != true }
            ?? accessibleLessons.first

        let primaryIndex = primaryLesson.flatMap { target in
            accessibleLessons.firstIndex { $0.id == target.id }
        } ?? 0
        let primaryNum = LearningHelpers.paddedNumber(primaryIndex + 1)

        // Tính sẵn số thứ tự chạy xuyên suốt các chương
        var sequenceNumberById: [String: Int] = [:]
        var cursor = 0
        for chapter in chapters {
            let items = accessibleLessons.filter { $0.chapterId == chapter.id }
            for lesson in items {
                cursor += 1
                sequenceNumberById[lesson.id] = cursor
            }
        }

        return ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                // Header nền mực xanh đậm #27293F
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Button(action: onBack) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(AppTheme.inkNavy)
                                .frame(width: 36, height: 36)
                                .background(Circle().fill(Color.white))
                        }
                        .accessibilityLabel("Quay lại Trang chủ")

                        Spacer()

                        Text("Lớp \(course.gradeId) · \(subject?.name ?? "")")
                            .font(AppFont.display(13, weight: .semibold))
                            .foregroundColor(AppTheme.blushPink)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text(course.title)
                            .font(AppFont.display(24, weight: .bold))
                            .foregroundColor(.white)
                            .fixedSize(horizontal: false, vertical: true)

                        HStack(spacing: 12) {
                            if let teacher {
                                InitialsAvatarView(name: teacher.name, size: 36)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(teacher?.name ?? "")
                                    .font(AppFont.display(15, weight: .bold))
                                    .foregroundColor(.white)
                                Text("\(accessibleLessons.count) bài học · Đã học \(completedCount)/\(accessibleLessons.count) bài")
                                    .font(AppFont.body(12, weight: .semibold))
                                    .foregroundColor(AppTheme.textOnDarkMuted)
                                    .monospacedDigit()
                            }
                        }
                    }

                    if let primaryLesson {
                        Button {
                            onOpenLesson(primaryLesson.id)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 13))
                                Text(
                                    (completedCount > 0 || inProgressLesson != nil)
                                        ? "Học tiếp bài \(primaryNum)"
                                        : "Bắt đầu bài \(primaryNum)"
                                )
                                .font(AppFont.display(15, weight: .bold))
                            }
                            .foregroundColor(AppTheme.inkNavy)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(
                                RoundedRectangle(cornerRadius: AppTheme.radiusDefault, style: .continuous)
                                    .fill(AppTheme.blushPink)
                            )
                        }
                    }
                }
                .padding(.horizontal, AppTheme.pageMargin)
                .padding(.top, 14)
                .padding(.bottom, 24)
                .background(AppTheme.cardDark)

                // Danh sách chương có thể mở / thu gọn
                VStack(alignment: .leading, spacing: 24) {
                    ForEach(Array(chapters.enumerated()), id: \.element.id) { index, chapter in
                        let chapterLessons = accessibleLessons.filter { $0.chapterId == chapter.id }
                        if !chapterLessons.isEmpty {
                            let isExpanded = !collapsedChapterIds.contains(chapter.id)
                            chapterSection(
                                orderNumber: index + 1,
                                chapter: chapter,
                                lessons: chapterLessons,
                                isExpanded: isExpanded,
                                sequenceNumberById: sequenceNumberById
                            )
                        }
                    }
                }
                .padding(.horizontal, AppTheme.pageMargin)
                .padding(.vertical, 24)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
    }

    private func chapterSection(
        orderNumber: Int,
        chapter: Chapter,
        lessons: [Lesson],
        isExpanded: Bool,
        sequenceNumberById: [String: Int]
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation(.easeOut(duration: 0.16)) {
                    if isExpanded {
                        collapsedChapterIds.insert(chapter.id)
                    } else {
                        collapsedChapterIds.remove(chapter.id)
                    }
                }
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Chương \(orderNumber)")
                            .font(AppFont.body(12, weight: .semibold))
                            .foregroundColor(AppTheme.textSecondary)
                        Text(chapter.title)
                            .font(AppFont.display(20, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(AppTheme.textSecondary)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding(.vertical, 6)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 0) {
                    ForEach(Array(lessons.enumerated()), id: \.element.id) { idx, lesson in
                        let seq = sequenceNumberById[lesson.id] ?? (idx + 1)
                        lessonRow(lesson: lesson, number: LearningHelpers.paddedNumber(seq))
                        if idx < lessons.count - 1 {
                            Divider().background(AppTheme.hairline)
                        }
                    }
                }
            }
        }
    }

    private func lessonRow(lesson: Lesson, number: String) -> some View {
        let status = store.lessonStatus(for: lesson.id)
        let isActive = status == .inProgress
        let isDone = status == .completed

        var tags: [String] = []
        if lesson.youtubeStatus != .none { tags.append("Video") }
        if lesson.outlineId != nil { tags.append("Đọc") }
        if !lesson.exercises.isEmpty { tags.append("Luyện tập") }
        let metaText = "\(tags.isEmpty ? "Bài học" : tags.joined(separator: " & ")) · \(lesson.durationLabel)"

        return Button {
            onOpenLesson(lesson.id)
        } label: {
            HStack(spacing: 12) {
                Text(number)
                    .font(AppFont.display(13, weight: .semibold))
                    .monospacedDigit()
                    .foregroundColor(
                        isActive ? .white : (isDone ? AppTheme.textPrimary : AppTheme.textSecondary)
                    )
                    .frame(width: 28, height: 28)
                    .background(
                        Circle().fill(
                            isActive ? AppTheme.inkNavy : (isDone ? AppTheme.mathTint : AppTheme.surfaceLow)
                        )
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(lesson.title)
                        .font(AppFont.display(17, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                        .lineLimit(1)
                    Text(metaText)
                        .font(AppFont.body(13, weight: .medium))
                        .foregroundColor(isActive ? AppTheme.textPrimary : AppTheme.textSecondary)
                }

                Spacer(minLength: 8)

                if isDone {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 13, weight: .semibold))
                        Text("Đã học")
                            .font(AppFont.display(12, weight: .semibold))
                    }
                    .foregroundColor(AppTheme.success)
                } else if isActive {
                    Text("Đang học")
                        .font(AppFont.display(12, weight: .bold))
                        .foregroundColor(AppTheme.inkNavy)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(AppTheme.blushPink))
                } else {
                    Text("Chưa học")
                        .font(AppFont.display(12, weight: .semibold))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .padding(.horizontal, isActive ? 12 : 6)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.radiusMedium, style: .continuous)
                    .fill(isActive ? AppTheme.mathTint : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, isActive ? 4 : 0)
    }
}
