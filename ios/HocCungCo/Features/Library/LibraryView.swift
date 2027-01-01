import SwiftUI

public struct LibraryView: View {
    @EnvironmentObject private var store: AppStore
    @Binding public var path: NavigationPath
    @State private var selectedSegment: Int = 0 // 0: Đã lưu, 1: Đang học, 2: Hoàn thành, 3: Đã tải

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                Picker("Thư viện", selection: $selectedSegment) {
                    Text("Đã lưu").tag(0)
                    Text("Đang học").tag(1)
                    Text("Hoàn thành").tag(2)
                    Text("Đã tải").tag(3)
                }
                .pickerStyle(.segmented)

                if selectedSegment == 0 {
                    let saved = store.savedLessonIds.compactMap { id in MockCatalog.lessons.first(where: { $0.id == id }) }
                    if saved.isEmpty {
                        EmptyStateView(title: "Chưa có bài đã lưu", message: "Bấm biểu tượng Lưu ở bài giảng để xem lại nhanh tại đây.")
                    } else {
                        ForEach(saved) { lesson in
                            if lesson.publicationStatus == .archived {
                                HStack {
                                    Label("“\(lesson.title)” đã bị gỡ khỏi danh sách xuất bản.", systemImage: "exclamationmark.triangle.fill")
                                        .font(.footnote)
                                    Spacer()
                                    Button("Xóa") { store.toggleSave(lessonId: lesson.id) }.font(.caption.bold())
                                }
                                .padding()
                                .background(DesignTokens.accent.opacity(0.25), in: RoundedRectangle(cornerRadius: 16))
                            } else {
                                lessonRow(lesson)
                            }
                        }
                    }
                } else if selectedSegment == 1 {
                    let ongoing = MockCatalog.lessons.filter { store.progressMap[$0.id]?.state == .inProgress }
                    if ongoing.isEmpty {
                        EmptyStateView(title: "Chưa có bài đang học", message: "Các bài học đang xem dở sẽ xuất hiện tại đây.")
                    } else {
                        ForEach(ongoing) { lessonRow($0) }
                    }
                } else if selectedSegment == 2 {
                    let done = MockCatalog.lessons.filter { store.progressMap[$0.id]?.state == .completed }
                    if done.isEmpty {
                        EmptyStateView(title: "Chưa có bài hoàn thành", message: "Bấm “Đánh dấu đã học” trong bài học khi con đã hoàn tất.")
                    } else {
                        ForEach(done) { lessonRow($0) }
                    }
                } else {
                    if store.downloadedDocumentIds.isEmpty {
                        EmptyStateView(title: "Chưa có tài liệu tải về", message: "Tài liệu PDF đã tải sẽ xuất hiện ở đây để đọc offline.")
                    } else {
                        ForEach(Array(store.downloadedDocumentIds), id: \.self) { docId in
                            Label("Tài liệu offline: \(docId).pdf", systemImage: "doc.richtext.fill")
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
            }
            .padding()
        }
        .background(DesignTokens.background.ignoresSafeArea())
        .navigationTitle("Thư viện")
    }

    private func lessonRow(_ lesson: Lesson) -> some View {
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
