import SwiftUI

public struct CourseDetailView: View {
    @EnvironmentObject private var store: AppStore
    public let courseId: String

    public var body: some View {
        ScrollView {
            if let course = MockCatalog.courses.first(where: { $0.id == courseId }) {
                let chapters = MockCatalog.chapters.filter { $0.courseId == course.id }.sorted { $0.order < $1.order }
                let accessible = MockCatalog.lessons.filter { $0.courseId == course.id && AccessControl.isAccessible($0, joinedGroupIds: store.joinedGroupIds) }
                let completed = accessible.filter { store.progressMap[$0.id]?.isCompleted == true }.count
                let ratio = accessible.isEmpty ? 0 : Double(completed) / Double(accessible.count)

                VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                        Text("Lớp \(course.gradeId)").font(.caption.weight(.semibold)).foregroundStyle(DesignTokens.primary)
                        Text(course.title).font(.title2.bold())
                        Text(course.description).font(.subheadline).foregroundStyle(DesignTokens.textSecondary)
                        ProgressIndicatorView(value: ratio, label: "Tiến độ (\(completed)/\(accessible.count) bài)", isCompleted: ratio == 1 && !accessible.isEmpty)
                    }
                    .padding()
                    .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.xl))

                    ForEach(chapters) { chapter in
                        let chapterLessons = accessible.filter { $0.chapterId == chapter.id }
                        if !chapterLessons.isEmpty {
                            DisclosureGroup(chapter.title) {
                                VStack(spacing: 8) {
                                    ForEach(chapterLessons) { lesson in
                                        let state = store.progressMap[lesson.id]?.state ?? .notStarted
                                        NavigationLink(value: AppDestination.lesson(lesson.id)) {
                                            HStack {
                                                Image(systemName: state == .completed ? "checkmark.circle.fill" : state == .inProgress ? "play.circle.fill" : "circle")
                                                    .foregroundStyle(state == .completed ? DesignTokens.secondary : state == .inProgress ? DesignTokens.primary : DesignTokens.textSecondary)
                                                VStack(alignment: .leading) {
                                                    Text(lesson.title).font(.subheadline.weight(.semibold)).foregroundStyle(DesignTokens.textPrimary)
                                                    Text(state == .completed ? "Đã hoàn thành" : state == .inProgress ? "Đang học" : "Chưa học")
                                                        .font(.caption).foregroundStyle(DesignTokens.textSecondary)
                                                }
                                                Spacer()
                                            }
                                            .padding(.vertical, 6)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.top, 8)
                            }
                            .padding()
                            .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.lg))
                        }
                    }
                }
                .padding()
            }
        }
        .background(DesignTokens.background.ignoresSafeArea())
        .navigationTitle("Bộ bài giảng")
    }
}
