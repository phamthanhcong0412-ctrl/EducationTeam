import SwiftUI

public struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    @Binding public var path: NavigationPath
    @State private var lessons: [Lesson] = []
    @State private var isLoading = false
    @State private var loadError: AppError? = nil

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                // Header & Audio guide for Grades 1–2
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(store.gradeBand == .early ? "Chào con yêu," : "Chào con,")
                            .font(.subheadline)
                            .foregroundStyle(DesignTokens.textSecondary)
                        Text(store.profile.displayName)
                            .font(.title2.bold())
                            .foregroundStyle(DesignTokens.textPrimary)
                    }
                    Spacer()
                    if store.gradeBand == .early {
                        Button {
                            store.speechGuide.toggleSpeak(
                                text: "Chào \(store.profile.displayName). Hôm nay con hãy chọn một bài học cùng cô Lan nhé.",
                                soundEnabled: store.soundEnabled
                            )
                        } label: {
                            Label(store.speechGuide.isSpeaking ? "Dừng đọc" : "Nghe hướng dẫn", systemImage: "speaker.wave.2.fill")
                                .font(.footnote.weight(.semibold))
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(DesignTokens.accent.opacity(0.35), in: RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }

                // Grade selector
                GradeSelector(selectedGradeId: Binding(
                    get: { store.profile.gradeId },
                    set: { store.setGrade($0) }
                ))

                // Continue Learning (ONLY when in-progress exists)
                if let ongoing = firstInProgressLesson {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Tiếp tục học").font(.headline)
                        VStack(alignment: .leading, spacing: 10) {
                            Text(ongoing.title).font(.headline)
                            ProgressIndicatorView(value: max(0.35, store.progressMap[ongoing.id]?.videoProgress ?? 0.35), label: "Đang học")
                            PrimaryButton(title: "Học tiếp", systemImage: "play.fill", gradeBand: store.gradeBand) {
                                path.append(AppDestination.lesson(ongoing.id))
                            }
                        }
                        .padding()
                        .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.xl))
                    }
                }

                // Primary Teacher
                if let primaryTeacher = MockCatalog.teachers.first(where: \.isPrimary) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Giáo viên chính").font(.headline)
                        TeacherCard(
                            teacher: primaryTeacher,
                            isFollowed: store.followedTeacherIds.contains(primaryTeacher.id),
                            onToggleFollow: { store.toggleFollow(teacherId: primaryTeacher.id) },
                            onOpenProfile: { path.append(AppDestination.teacher(primaryTeacher.id)) }
                        )
                    }
                }

                // Lessons for grade
                VStack(alignment: .leading, spacing: 12) {
                    Text("Bài mới của cô (Lớp \(store.profile.gradeId))").font(.headline)
                    if isLoading {
                        LoadingSkeletonView(count: 3)
                    } else if let loadError {
                        ErrorStateView(error: loadError) { Task { await loadData() } }
                    } else if lessons.isEmpty {
                        EmptyStateView(title: "Chưa có bài cho lớp này", message: "Thử chọn khối lớp khác hoặc kiểm tra lại mục Khám phá.")
                    } else {
                        ForEach(lessons) { lesson in
                            LessonCard(
                                lesson: lesson,
                                teacherName: MockCatalog.teachers.first(where: { $0.id == lesson.teacherId })?.name ?? "",
                                subjectName: MockCatalog.subjects.first(where: { $0.id == lesson.subjectId })?.shortName ?? "",
                                progress: store.progressMap[lesson.id],
                                isSaved: store.savedLessonIds.contains(lesson.id),
                                gradeBand: store.gradeBand,
                                onOpen: { path.append(AppDestination.lesson(lesson.id)) },
                                onToggleSave: { store.toggleSave(lessonId: lesson.id) }
                            )
                        }
                    }
                }
            }
            .padding(DesignTokens.Spacing.md)
        }
        .background(DesignTokens.background.ignoresSafeArea())
        .navigationTitle("Trang chủ")
        .task(id: "\(store.profile.gradeId)-\(store.joinedGroupIds.count)-\(store.simulationMode.rawValue)") {
            await loadData()
        }
    }

    private var firstInProgressLesson: Lesson? {
        let inProgIds = store.progressMap.values.filter { $0.state == .inProgress }.sorted { $0.updatedAt > $1.updatedAt }.map(\.lessonId)
        for id in inProgIds {
            if let l = MockCatalog.lessons.first(where: { $0.id == id && AccessControl.isAccessible($0, joinedGroupIds: store.joinedGroupIds) }) {
                return l
            }
        }
        return nil
    }

    private func loadData() async {
        isLoading = true
        loadError = nil
        do {
            let page = try await store.repository.fetchLessons(
                filter: LessonFilter(gradeId: store.profile.gradeId),
                joinedGroupIds: store.joinedGroupIds,
                page: 1,
                pageSize: 20
            )
            lessons = page.items
        } catch let err as AppError {
            loadError = err
        } catch {
            loadError = .serverUnavailable
        }
        isLoading = false
    }
}
