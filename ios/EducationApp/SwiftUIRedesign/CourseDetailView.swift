import SwiftUI

public struct CourseDetailView: View {
    @ObservedObject var store: LearningStore
    public let courseId: String
    @Binding var path: NavigationPath

    @State private var expandedChapters: Set<String> = []
    @State private var hasInitialized = false
    @Environment(\.dismiss) private var dismiss

    public init(store: LearningStore, courseId: String, path: Binding<NavigationPath>) {
        self.store = store
        self.courseId = courseId
        self._path = path
    }

    private var course: Course? {
        store.catalog.courses.first(where: { $0.id == courseId })
    }

    private var chapters: [Chapter] {
        store.catalog.chapters
            .filter { $0.courseId == courseId }
            .sorted { $0.order < $1.order }
    }

    private var accessibleLessons: [Lesson] {
        store.accessibleLessons()
            .filter { $0.courseId == courseId }
            .sorted { $0.order < $1.order }
    }

    private var completedCount: Int {
        accessibleLessons.filter { store.status(for: $0.id) == .completed }.count
    }

    private var primaryLesson: Lesson? {
        let inProgress = accessibleLessons
            .filter { store.status(for: $0.id) == .inProgress }
            .sorted {
                (store.progressMap[$0.id]?.updatedAt ?? .distantPast) >
                (store.progressMap[$1.id]?.updatedAt ?? .distantPast)
            }
            .first
        return inProgress
            ?? accessibleLessons.first(where: { store.status(for: $0.id) != .completed })
            ?? accessibleLessons.first
    }

    public var body: some View {
        ScrollView {
            if let course {
                let teacher = store.catalog.teachers.first(where: { $0.id == course.teacherId })
                let subject = store.catalog.subjects.first(where: { $0.id == course.subjectId })
                let targetIdx = (primaryLesson.flatMap { t in accessibleLessons.firstIndex(where: { $0.id == t.id }) } ?? 0) + 1
                let paddedTarget = String(format: "%02d", targetIdx)
                let hasProgress = accessibleLessons.contains { store.status(for: $0.id) != .notStarted }

                VStack(alignment: .leading, spacing: 0) {
                    // Compact Ink Navy Header Block matching Stitch BoBaiGiang.html
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Button {
                                dismiss()
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(AppColor.ink)
                                    .frame(width: 36, height: 36)
                                    .background(Color.white)
                                    .clipShape(Circle())
                            }
                            .accessibilityLabel("Quay lại Trang chủ")

                            Spacer()

                            Text("Lớp \(course.gradeId) · \(subject?.name ?? "Môn học")")
                                .font(.footnote.weight(.semibold))
                                .foregroundColor(AppColor.blush)
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text(course.title)
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.white)

                            HStack(spacing: 12) {
                                if let teacher {
                                    InitialsAvatarView(name: teacher.name, size: 36)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(teacher?.name ?? "Giáo viên")
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                        .foregroundColor(.white)
                                    Text("\(accessibleLessons.count) bài học · Đã học \(completedCount)/\(accessibleLessons.count) bài")
                                        .font(.caption.weight(.semibold))
                                        .monospacedDigit()
                                        .foregroundColor(Color(hex: 0xD4D4DC))
                                }
                            }
                        }

                        if let target = primaryLesson {
                            Button {
                                path.append(HomeRoute.lesson(target.id))
                            } label: {
                                Label(
                                    hasProgress ? "Học tiếp bài \(paddedTarget)" : "Bắt đầu bài \(paddedTarget)",
                                    systemImage: "play.fill"
                                )
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                                .foregroundColor(AppColor.ink)
                                .frame(maxWidth: .infinity, minHeight: 48)
                                .background(AppColor.blush)
                                .clipShape(RoundedRectangle(cornerRadius: AppRadius.control, style: .continuous))
                            }
                        }
                    }
                    .padding(.horizontal, AppSpacing.page)
                    .padding(.top, 18)
                    .padding(.bottom, 24)
                    .background(AppColor.inkCard)

                    // Expandable Chapters with numbered circular badges
                    VStack(alignment: .leading, spacing: 24) {
                        ForEach(Array(chapters.enumerated()), id: \.element.id) { chIdx, chapter in
                            let chapterLessons = accessibleLessons.filter { $0.chapterId == chapter.id }
                            if !chapterLessons.isEmpty {
                                let isOpen = expandedChapters.contains(chapter.id)

                                VStack(alignment: .leading, spacing: 8) {
                                    Button {
                                        withAnimation(.easeOut(duration: 0.16)) {
                                            if isOpen {
                                                expandedChapters.remove(chapter.id)
                                            } else {
                                                expandedChapters.insert(chapter.id)
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text("Chương \(chIdx + 1)")
                                                    .font(.caption.weight(.semibold))
                                                    .foregroundColor(AppColor.textSecondary)
                                                Text(chapter.title)
                                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                                    .foregroundColor(AppColor.textPrimary)
                                            }
                                            Spacer()
                                            Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                                                .font(.footnote.weight(.semibold))
                                                .foregroundColor(AppColor.textSecondary)
                                        }
                                        .padding(.vertical, 6)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)

                                    if isOpen {
                                        VStack(spacing: 0) {
                                            ForEach(Array(chapterLessons.enumerated()), id: \.element.id) { _, lesson in
                                                let globalIdx = (accessibleLessons.firstIndex(where: { $0.id == lesson.id }) ?? 0) + 1
                                                lessonRow(lesson: lesson, number: globalIdx)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, AppSpacing.page)
                    .padding(.vertical, 24)
                }
                .onAppear {
                    if !hasInitialized {
                        expandedChapters = Set(chapters.map(\.id))
                        hasInitialized = true
                    }
                }
            } else {
                EditorialEmptyStateView(
                    systemImage: "book.closed",
                    title: "Không tìm thấy bộ bài giảng",
                    message: "Bộ bài giảng này không tồn tại hoặc đã bị gỡ."
                )
                .padding(AppSpacing.page)
            }
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationBarHidden(true)
    }

    private func lessonRow(lesson: Lesson, number: Int) -> some View {
        let status = store.status(for: lesson.id)
        let isActive = status == .inProgress
        let isDone = status == .completed
        let numText = String(format: "%02d", number)

        var formats: [String] = []
        if lesson.youtubeStatus != .none { formats.append("Video") }
        if lesson.outlineId != nil { formats.append("Đọc") }
        if !lesson.exercises.isEmpty { formats.append("Luyện tập") }
        let meta = formats.isEmpty
            ? (lesson.durationLabel ?? "Bài học")
            : "\(formats.joined(separator: " & "))\(lesson.durationLabel.map { " · \($0)" } ?? "")"

        return Button {
            path.append(HomeRoute.lesson(lesson.id))
        } label: {
            HStack(spacing: 12) {
                Text(numText)
                    .font(.system(.caption, design: .rounded).weight(.bold))
                    .monospacedDigit()
                    .foregroundColor(
                        isActive ? .white :
                        isDone ? AppColor.primary :
                        AppColor.textSecondary
                    )
                    .frame(width: 28, height: 28)
                    .background(
                        isActive ? AppColor.inkCard :
                        isDone ? AppColor.blushTint :
                        AppColor.surfaceLow
                    )
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(lesson.title)
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundColor(AppColor.textPrimary)
                        .lineLimit(1)
                    Text(meta)
                        .font(.caption.weight(.medium))
                        .foregroundColor(isActive ? AppColor.primary : AppColor.textSecondary)
                }

                Spacer()

                if isDone {
                    Label("Đã học", systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppColor.primary)
                } else if isActive {
                    Text("Đang học")
                        .font(.caption.weight(.bold))
                        .foregroundColor(AppColor.ink)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(AppColor.blush)
                        .clipShape(Capsule())
                } else {
                    Text("Chưa học")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppColor.textSecondary)
                }
            }
            .padding(.horizontal, isActive ? 12 : 6)
            .padding(.vertical, 14)
            .background(isActive ? AppColor.blushTint : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
            .overlay(alignment: .bottom) {
                if !isActive {
                    Divider().overlay(AppColor.hairline)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
