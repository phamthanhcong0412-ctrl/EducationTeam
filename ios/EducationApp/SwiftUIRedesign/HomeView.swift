import SwiftUI

public enum HomeRoute: Hashable {
    case course(String)
    case lesson(String)
}

public struct HomeView: View {
    @ObservedObject var store: LearningStore
    @State private var searchText = ""
    @State private var path = NavigationPath()

    public init(store: LearningStore) {
        self.store = store
    }

    private var gradeId: Int { store.profile.gradeId }
    private var accessibleLessons: [Lesson] { store.accessibleLessons() }

    private var gradeLessons: [Lesson] {
        let base = accessibleLessons.filter { $0.gradeId == gradeId }
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return base }
        return base.filter { lesson in
            let teacherName = store.catalog.teachers.first(where: { $0.id == lesson.teacherId })?.name.lowercased() ?? ""
            let subjectName = store.catalog.subjects.first(where: { $0.id == lesson.subjectId })?.name.lowercased() ?? ""
            return lesson.title.lowercased().contains(q)
                || teacherName.contains(q)
                || subjectName.contains(q)
        }
    }

    private var gradeSubjects: [Subject] {
        let base = store.catalog.subjects.filter { $0.gradeIds.contains(gradeId) }
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return base }
        return base.filter { $0.name.lowercased().contains(q) }
    }

    private var continueItem: (lesson: Lesson, progress: LessonProgress)? {
        let candidates = store.progressMap.values
            .filter { !$0.isCompleted }
            .sorted { $0.updatedAt > $1.updatedAt }
        for entry in candidates {
            if let lesson = accessibleLessons.first(where: { $0.id == entry.lessonId }) {
                return (lesson, entry)
            }
        }
        return nil
    }

    private var heroLesson: Lesson? {
        continueItem?.lesson ?? accessibleLessons.first(where: { $0.gradeId == gradeId })
    }

    public var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: AppSpacing.section) {
                    headerRow
                    titleAndSearch

                    if store.isOffline {
                        offlineBanner
                    }

                    if let lesson = heroLesson {
                        continueCard(lesson: lesson, isContinuing: continueItem?.lesson.id == lesson.id)
                    }

                    subjectsGrid
                    newLessonsList
                }
                .padding(.horizontal, AppSpacing.page)
                .padding(.vertical, AppSpacing.lg)
            }
            .background(AppColor.background.ignoresSafeArea())
            .navigationBarHidden(true)
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .course(let courseId):
                    CourseDetailView(store: store, courseId: courseId, path: $path)
                case .lesson(let lessonId):
                    LessonDetailView(store: store, lessonId: lessonId, path: $path)
                }
            }
        }
    }

    // MARK: - Sections (matching Stitch TrangChu.html)

    private var headerRow: some View {
        HStack(spacing: 12) {
            InitialsAvatarView(name: store.profile.displayName, size: 40)

            VStack(alignment: .leading, spacing: 1) {
                Text("Chào \(store.profile.displayName),")
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppColor.textSecondary)
                Text("Chúc buổi sáng vui")
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundColor(AppColor.textPrimary)
            }

            Spacer()

            Menu {
                ForEach(1...6, id: \.self) { grade in
                    Button {
                        store.selectGrade(grade)
                    } label: {
                        HStack {
                            Text("Lớp \(grade)")
                            if grade == gradeId {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text("Lớp \(gradeId)")
                        .font(.system(.footnote, design: .rounded).weight(.bold))
                    Image(systemName: "chevron.down")
                        .font(.caption2.weight(.semibold))
                }
                .foregroundColor(AppColor.textPrimary)
                .padding(.horizontal, 14)
                .frame(minHeight: 38)
                .background(AppColor.surfaceLow)
                .overlay(Capsule().stroke(AppColor.hairline, lineWidth: 1))
                .clipShape(Capsule())
            }
        }
    }

    private var titleAndSearch: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Hôm nay mình học gì?")
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .foregroundColor(AppColor.textPrimary)

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(AppColor.textSecondary)
                TextField("Tìm bài học, môn học, tên cô...", text: $searchText)
                    .font(.subheadline)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(AppColor.textSecondary)
                    }
                }
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 46)
            .background(AppColor.surfaceLow)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.control, style: .continuous))
        }
    }

    private var offlineBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "wifi.slash")
                .foregroundColor(AppColor.ink)
            Text("Đang ngoại tuyến — con vẫn mở được tài liệu đã tải.")
                .font(.footnote)
                .foregroundColor(AppColor.ink)
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(AppColor.sandTint)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.control, style: .continuous))
    }

    private func continueCard(lesson: Lesson, isContinuing: Bool) -> some View {
        let subject = store.catalog.subjects.first(where: { $0.id == lesson.subjectId })
        let teacher = store.catalog.teachers.first(where: { $0.id == lesson.teacherId })
        let courseLessons = accessibleLessons.filter { $0.courseId == lesson.courseId }
        let completedCount = courseLessons.filter { store.status(for: $0.id) == .completed }.count
        let ratio = courseLessons.isEmpty ? 0.0 : Double(completedCount) / Double(courseLessons.count)

        return VStack(alignment: .leading, spacing: 12) {
            Text(isContinuing ? "Học tiếp cùng cô" : "Bài gợi ý hôm nay")
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundColor(AppColor.textPrimary)

            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(subject?.name ?? "Bài giảng") · Lớp \(lesson.gradeId)")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppColor.blush)

                        Text(lesson.title)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        if let teacher {
                            Text(teacher.name)
                                .font(.subheadline)
                                .foregroundColor(Color(hex: 0xD4D4DC))
                        }
                    }

                    Spacer()

                    if let teacher {
                        InitialsAvatarView(name: teacher.name, size: 40)
                    }
                }

                if !courseLessons.isEmpty {
                    VStack(spacing: 8) {
                        HStack {
                            Text("Tiến độ bộ bài")
                                .font(.caption)
                                .foregroundColor(Color(hex: 0xD4D4DC))
                            Spacer()
                            Text("\(completedCount) / \(courseLessons.count) bài")
                                .font(.caption.weight(.semibold))
                                .monospacedDigit()
                                .foregroundColor(.white)
                        }
                        LessonProgressBar(value: max(isContinuing ? 0.2 : 0.0, ratio))
                    }
                }

                HStack {
                    Button {
                        path.append(HomeRoute.course(lesson.courseId))
                    } label: {
                        Text("Xem bộ bài")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(Color(hex: 0xD4D4DC))
                            .underline()
                    }

                    Spacer()

                    Button {
                        path.append(HomeRoute.lesson(lesson.id))
                    } label: {
                        Label(isContinuing ? "Học tiếp" : "Bắt đầu học", systemImage: "play.fill")
                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                            .foregroundColor(AppColor.ink)
                            .padding(.horizontal, 18)
                            .frame(minHeight: 44)
                            .background(AppColor.blush)
                            .clipShape(RoundedRectangle(cornerRadius: AppRadius.control, style: .continuous))
                    }
                }
            }
            .padding(20)
            .background(AppColor.inkCard)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
        }
    }

    private var subjectsGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Các môn học")
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundColor(AppColor.textPrimary)
                Spacer()
                Text("Chương trình Lớp \(gradeId)")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppColor.textSecondary)
            }

            let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(gradeSubjects) { subject in
                    let count = accessibleLessons.filter { $0.gradeId == gradeId && $0.subjectId == subject.id }.count
                    Button {
                        if let course = store.catalog.courses.first(where: { $0.subjectId == subject.id && $0.gradeId == gradeId }) {
                            path.append(HomeRoute.course(course.id))
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 16) {
                            SubjectBadgeView(subjectId: subject.id, sfSymbol: subject.sfSymbol, size: 48)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(subject.name)
                                    .font(.system(.headline, design: .rounded).weight(.bold))
                                    .foregroundColor(AppColor.textPrimary)
                                Text(count > 0 ? "\(count) bài giảng" : "Đang cập nhật")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(AppColor.textSecondary)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 128, alignment: .leading)
                        .padding(16)
                        .background(AppColor.subjectTint(for: subject.id))
                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var newLessonsList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Bài mới của cô")
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundColor(AppColor.textPrimary)

            if gradeLessons.isEmpty {
                Text("Chưa tìm thấy bài học phù hợp. Con thử gõ từ khóa khác hoặc đổi khối lớp nhé.")
                    .font(.subheadline)
                    .foregroundColor(AppColor.textSecondary)
                    .padding(.vertical, 12)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(gradeLessons.enumerated()), id: \.element.id) { index, lesson in
                        let subject = store.catalog.subjects.first(where: { $0.id == lesson.subjectId })
                        let teacher = store.catalog.teachers.first(where: { $0.id == lesson.teacherId })
                        let kindText = lesson.youtubeStatus != .none ? "Video" : "Trang đọc"

                        Button {
                            path.append(HomeRoute.lesson(lesson.id))
                        } label: {
                            HStack(spacing: 14) {
                                SubjectBadgeView(
                                    subjectId: lesson.subjectId,
                                    sfSymbol: subject?.sfSymbol ?? "book.fill",
                                    size: 52
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppRadius.control, style: .continuous)
                                        .stroke(AppColor.hairline, lineWidth: 1)
                                )

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lesson.title)
                                        .font(.system(.headline, design: .rounded).weight(.bold))
                                        .foregroundColor(AppColor.textPrimary)
                                        .lineLimit(1)
                                    Text("\(teacher?.name ?? "") · \(subject?.name ?? "")")
                                        .font(.subheadline)
                                        .foregroundColor(AppColor.textSecondary)
                                        .lineLimit(1)
                                    Text("\(kindText)\(lesson.durationLabel.map { " · \($0)" } ?? "")")
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(AppColor.primary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(AppColor.textSecondary)
                            }
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if index < gradeLessons.count - 1 {
                            Divider().overlay(AppColor.hairline)
                        }
                    }
                }
            }
        }
    }
}
