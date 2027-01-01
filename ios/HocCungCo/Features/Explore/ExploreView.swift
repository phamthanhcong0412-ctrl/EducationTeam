import SwiftUI

public struct ExploreView: View {
    @EnvironmentObject private var store: AppStore
    @Binding public var path: NavigationPath

    @State private var segment: Int = 0 // 0: Bài giảng, 1: Giáo viên
    @State private var filter = LessonFilter()
    @State private var lessons: [Lesson] = []
    @State private var showFilterSheet = false
    @State private var isLoading = false
    @State private var loadError: AppError? = nil

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                Picker("Chế độ khám phá", selection: $segment) {
                    Text("Bài giảng").tag(0)
                    Text("Giáo viên").tag(1)
                }
                .pickerStyle(.segmented)

                if segment == 0 {
                    // Active filter chips + filter sheet button
                    HStack {
                        Button {
                            showFilterSheet = true
                        } label: {
                            Label("Bộ lọc", systemImage: "line.3.horizontal.decrease.circle")
                                .font(.subheadline.weight(.semibold))
                                .frame(minHeight: 44)
                                .padding(.horizontal, 14)
                                .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: 14))
                        }
                        if filter != LessonFilter() {
                            Button("Xóa bộ lọc") { filter = LessonFilter() }
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.red)
                        }
                        Spacer()
                    }

                    if isLoading {
                        LoadingSkeletonView(count: 4)
                    } else if let loadError {
                        ErrorStateView(error: loadError) { Task { await loadLessons() } }
                    } else if lessons.isEmpty {
                        EmptyStateView(
                            title: "Không có bài giảng phù hợp",
                            message: "Thử xóa bớt bộ lọc để xem toàn bộ bài giảng công khai.",
                            actionTitle: "Xóa bộ lọc",
                            onAction: { filter = LessonFilter() }
                        )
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
                } else {
                    ForEach(MockCatalog.teachers) { teacher in
                        TeacherCard(
                            teacher: teacher,
                            isFollowed: store.followedTeacherIds.contains(teacher.id),
                            onToggleFollow: { store.toggleFollow(teacherId: teacher.id) },
                            onOpenProfile: { path.append(AppDestination.teacher(teacher.id)) }
                        )
                    }
                }
            }
            .padding(DesignTokens.Spacing.md)
        }
        .background(DesignTokens.background.ignoresSafeArea())
        .navigationTitle("Khám phá")
        .searchable(text: $filter.query, prompt: "Tìm bài giảng hoặc từ khóa...")
        .sheet(isPresented: $showFilterSheet) {
            NavigationStack {
                Form {
                    Section("Khối lớp") {
                        Picker("Lớp", selection: $filter.gradeId) {
                            Text("Tất cả lớp").tag(Int?.none)
                            ForEach(MockCatalog.grades) { g in
                                Text(g.label).tag(Optional(g.id))
                            }
                        }
                    }
                    Section("Môn học") {
                        Picker("Môn", selection: $filter.subjectId) {
                            Text("Tất cả môn").tag(String?.none)
                            ForEach(MockCatalog.subjects) { s in
                                Text(s.name).tag(Optional(s.id))
                            }
                        }
                    }
                    Section("Loại nội dung") {
                        Toggle("Có Đề cương", isOn: $filter.requireOutline)
                        Toggle("Có Bài tập", isOn: $filter.requireExercise)
                        Toggle("Có Tài liệu PDF", isOn: $filter.requirePDF)
                    }
                }
                .navigationTitle("Bộ lọc chi tiết")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Xong") { showFilterSheet = false }
                    }
                }
            }
        }
        .task(id: "\(filter)-\(store.joinedGroupIds.count)") {
            await loadLessons()
        }
    }

    private func loadLessons() async {
        isLoading = true
        loadError = nil
        do {
            lessons = try await store.repository.fetchLessons(
                filter: filter,
                joinedGroupIds: store.joinedGroupIds,
                page: 1,
                pageSize: 30
            ).items
        } catch let err as AppError {
            loadError = err
        } catch {
            loadError = .serverUnavailable
        }
        isLoading = false
    }
}
