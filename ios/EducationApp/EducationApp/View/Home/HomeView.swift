import SwiftUI

/// Màn 1: Trang chủ (tham chiếu trực tiếp Stitch `TrangChu.html`).
/// Bố cục gọn, rõ ràng theo đúng thứ tự:
/// 1. Header nhỏ: avatar chữ cái, lời chào, menu chọn nhanh Lớp 1–6.
/// 2. Tiêu đề lớn "Hôm nay mình học gì?" + ô tìm kiếm lọc tức thì.
/// 3. Thẻ nổi bật nền mực xanh `#27293F`: "Học tiếp cùng cô".
/// 4. Lưới môn học pastel 2 cột kèm minh họa nét mực.
/// 5. Danh sách dọc "Bài mới của cô" với đường kẻ phân cách mảnh.
struct HomeView: View {
    @EnvironmentObject private var store: LearningStore

    let onOpenCourse: (String) -> Void
    let onOpenLesson: (String) -> Void

    @State private var searchText: String = ""

    private var gradeId: Int { store.profile.gradeId }

    private var gradeLessons: [Lesson] {
        store.accessibleLessons(for: gradeId)
    }

    /// Ưu tiên bài đang học dở gần nhất của lớp hiện tại; nếu không có thì lấy bài đầu tiên.
    private var heroEntry: (lesson: Lesson, isContinuing: Bool)? {
        let inProgress = store.progressMap.values
            .filter { ProgressHelper.status(for: $0) == .inProgress }
            .sorted { $0.updatedAt > $1.updatedAt }
            .compactMap { entry in gradeLessons.first { $0.id == entry.lessonId } }
            .first

        if let inProgress {
            return (inProgress, true)
        }
        if let first = gradeLessons.first {
            return (first, false)
        }
        return nil
    }

    private var query: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private var visibleSubjects: [Subject] {
        store.catalog.subjects.filter { subject in
            query.isEmpty || subject.name.lowercased().contains(query)
        }
    }

    private var visibleLessons: [Lesson] {
        gradeLessons.filter { lesson in
            guard !query.isEmpty else { return true }
            let subName = store.subject(for: lesson.subjectId)?.name.lowercased() ?? ""
            let teaName = store.teacher(for: lesson.teacherId)?.name.lowercased() ?? ""
            return lesson.title.lowercased().contains(query)
                || subName.contains(query)
                || teaName.contains(query)
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: AppTheme.sectionSpacing) {
                headerBar
                titleAndSearchSection
                if let entry = heroEntry {
                    continueLearningSection(lesson: entry.lesson, isContinuing: entry.isContinuing)
                }
                subjectsGridSection
                newLessonsSection
            }
            .padding(.horizontal, AppTheme.pageMargin)
            .padding(.top, 14)
            .padding(.bottom, 32)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - 1. Header nhỏ gọn + menu chọn lớp

    private var headerBar: some View {
        HStack(spacing: 12) {
            InitialsAvatarView(name: store.profile.displayName, size: 40)

            VStack(alignment: .leading, spacing: 1) {
                Text("Chào \(store.profile.displayName),")
                    .font(AppFont.body(13, weight: .medium))
                    .foregroundColor(AppTheme.textSecondary)
                Text("Chúc buổi sáng vui")
                    .font(AppFont.display(17, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Menu {
                ForEach(store.catalog.grades) { grade in
                    Button {
                        store.setGrade(grade.id)
                    } label: {
                        HStack {
                            Text(grade.label)
                            if grade.id == gradeId {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text("Lớp \(gradeId)")
                        .font(AppFont.display(13, weight: .semibold))
                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .foregroundColor(AppTheme.textPrimary)
                .padding(.horizontal, 14)
                .frame(minHeight: 40)
                .background(
                    Capsule()
                        .fill(AppTheme.surfaceLow)
                        .overlay(Capsule().stroke(AppTheme.hairline, lineWidth: 1))
                )
            }
            .accessibilityLabel("Chọn khối lớp, hiện tại là Lớp \(gradeId)")
        }
    }

    // MARK: - 2. Tiêu đề lớn & ô tìm kiếm

    private var titleAndSearchSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Hôm nay mình học gì?")
                .font(AppFont.display(28, weight: .heavy))
                .foregroundColor(AppTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(AppTheme.textSecondary)
                TextField("Tìm bài học, môn học, tên cô...", text: $searchText)
                    .font(AppFont.body(14))
                    .foregroundColor(AppTheme.textPrimary)
                    .autocorrectionDisabled()
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    .accessibilityLabel("Xóa từ khóa tìm kiếm")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.radiusDefault, style: .continuous)
                    .fill(AppTheme.surfaceLow)
            )
        }
    }

    // MARK: - 3. Thẻ nổi bật nền mực đậm #27293F

    private func continueLearningSection(lesson: Lesson, isContinuing: Bool) -> some View {
        let subject = store.subject(for: lesson.subjectId)
        let teacher = store.teacher(for: lesson.teacherId)
        let course = store.course(for: lesson.courseId)
        let courseLessons = store.accessibleLessons(in: lesson.courseId)
        let doneCount = courseLessons.filter { store.progressMap[$0.id]?.isCompleted == true }.count
        let progressRatio = courseLessons.isEmpty ? 0 : Double(doneCount) / Double(courseLessons.count)

        return VStack(alignment: .leading, spacing: 12) {
            Text(isContinuing ? "Học tiếp cùng cô" : "Bài gợi ý hôm nay")
                .font(AppFont.display(17, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)

            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(subject?.name ?? "Bài học") · Lớp \(lesson.gradeId)")
                            .font(AppFont.display(12, weight: .semibold))
                            .foregroundColor(AppTheme.blushPink)

                        Text(lesson.title)
                            .font(AppFont.display(20, weight: .bold))
                            .foregroundColor(.white)
                            .fixedSize(horizontal: false, vertical: true)

                        if let teacher {
                            Text(teacher.name)
                                .font(AppFont.body(14))
                                .foregroundColor(AppTheme.textOnDarkMuted)
                        }
                    }

                    Spacer(minLength: 8)

                    if let teacher {
                        InitialsAvatarView(name: teacher.name, size: 40)
                    }
                }

                if !courseLessons.isEmpty {
                    VStack(spacing: 8) {
                        HStack {
                            Text("Tiến độ bộ bài")
                                .font(AppFont.body(12))
                                .foregroundColor(AppTheme.textOnDarkMuted)
                            Spacer()
                            Text("\(doneCount) / \(courseLessons.count) bài")
                                .font(AppFont.display(12, weight: .semibold))
                                .foregroundColor(.white)
                                .monospacedDigit()
                        }
                        LessonProgressBar(ratio: progressRatio)
                    }
                }

                HStack {
                    if let course {
                        Button {
                            onOpenCourse(course.id)
                        } label: {
                            Text("Xem bộ bài")
                                .font(AppFont.display(13, weight: .semibold))
                                .foregroundColor(AppTheme.textOnDarkMuted)
                                .underline()
                        }
                    }

                    Spacer()

                    Button {
                        onOpenLesson(lesson.id)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 12))
                            Text(isContinuing ? "Học tiếp" : "Bắt đầu học")
                                .font(AppFont.display(15, weight: .bold))
                        }
                        .foregroundColor(AppTheme.inkNavy)
                        .padding(.horizontal, 20)
                        .frame(minHeight: 44)
                        .background(
                            RoundedRectangle(cornerRadius: AppTheme.radiusDefault, style: .continuous)
                                .fill(AppTheme.blushPink)
                        )
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.radiusLarge, style: .continuous)
                    .fill(AppTheme.cardDark)
            )
        }
    }

    // MARK: - 4. Lưới môn học pastel 2 cột

    private var subjectsGridSection: some View {
        let columns = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Các môn học")
                    .font(AppFont.display(17, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text("Chương trình Lớp \(gradeId)")
                    .font(AppFont.body(12, weight: .semibold))
                    .foregroundColor(AppTheme.textSecondary)
            }

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(visibleSubjects) { subject in
                    let count = gradeLessons.filter { $0.subjectId == subject.id }.count
                    let targetCourse = store.catalog.courses.first {
                        $0.gradeId == gradeId && $0.subjectId == subject.id
                    } ?? store.catalog.courses.first { $0.gradeId == gradeId }

                    Button {
                        if let targetCourse {
                            onOpenCourse(targetCourse.id)
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 16) {
                            ZStack {
                                RoundedRectangle(cornerRadius: AppTheme.radiusDefault, style: .continuous)
                                    .fill(Color.white)
                                    .frame(width: 48, height: 48)
                                SubjectIllustrationView(subjectId: subject.id, size: 32)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(subject.name)
                                    .font(AppFont.display(17, weight: .bold))
                                    .foregroundColor(AppTheme.textPrimary)
                                Text(count > 0 ? "\(count) bài học" : "Đang cập nhật")
                                    .font(AppFont.body(12, weight: .semibold))
                                    .foregroundColor(AppTheme.textSecondary)
                                    .monospacedDigit()
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 128, alignment: .leading)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: AppTheme.radiusLarge, style: .continuous)
                                .fill(AppTheme.subjectTint(for: subject.id))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 5. Danh sách dọc "Bài mới của cô"

    private var newLessonsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Bài mới của cô")
                .font(AppFont.display(17, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)

            if visibleLessons.isEmpty {
                Text("Chưa tìm thấy bài học phù hợp. Con thử gõ từ khóa khác hoặc đổi lớp nhé.")
                    .font(AppFont.body(14))
                    .foregroundColor(AppTheme.textSecondary)
                    .padding(.vertical, 12)
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(Array(visibleLessons.enumerated()), id: \.element.id) { index, lesson in
                        lessonRow(lesson: lesson)
                        if index < visibleLessons.count - 1 {
                            Divider()
                                .background(AppTheme.hairline)
                        }
                    }
                }
            }
        }
    }

    private func lessonRow(lesson: Lesson) -> some View {
        let subject = store.subject(for: lesson.subjectId)
        let teacher = store.teacher(for: lesson.teacherId)
        let isSaved = store.savedLessonIds.contains(lesson.id)
        let kindText = lesson.youtubeStatus != .none ? "Video" : "Trang đọc"

        return HStack(spacing: 12) {
            Button {
                onOpenLesson(lesson.id)
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: AppTheme.radiusDefault, style: .continuous)
                            .fill(AppTheme.subjectTint(for: lesson.subjectId))
                            .frame(width: 56, height: 56)
                        SubjectIllustrationView(subjectId: lesson.subjectId, size: 32)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(lesson.title)
                            .font(AppFont.display(17, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                            .lineLimit(1)

                        Text("\(teacher?.name ?? "") · \(subject?.name ?? "")")
                            .font(AppFont.body(14))
                            .foregroundColor(AppTheme.textSecondary)
                            .lineLimit(1)

                        Text("\(kindText) · \(lesson.durationLabel)")
                            .font(AppFont.display(12, weight: .semibold))
                            .foregroundColor(AppTheme.textPrimary)
                    }

                    Spacer(minLength: 4)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button {
                store.toggleSaved(lesson.id)
            } label: {
                Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(isSaved ? AppTheme.textPrimary : AppTheme.textSecondary)
                    .frame(width: 36, height: 36)
            }
            .accessibilityLabel(isSaved ? "Bỏ lưu bài \(lesson.title)" : "Lưu bài \(lesson.title)")

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppTheme.textSecondary)
        }
        .padding(.vertical, 14)
    }
}
