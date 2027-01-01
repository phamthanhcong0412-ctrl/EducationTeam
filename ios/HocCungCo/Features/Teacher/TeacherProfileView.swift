import SwiftUI

public struct TeacherProfileView: View {
    @EnvironmentObject private var store: AppStore
    public let teacherId: String

    public var body: some View {
        ScrollView {
            if let teacher = MockCatalog.teachers.first(where: { $0.id == teacherId }) {
                let courses = MockCatalog.courses.filter { $0.teacherId == teacher.id }
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.lg) {
                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                        Text(teacher.name).font(.title2.bold())
                        Text(teacher.title).font(.subheadline).foregroundStyle(DesignTokens.textSecondary)
                        Text(teacher.bio).font(.body).foregroundStyle(DesignTokens.textPrimary)
                        PrimaryButton(
                            title: store.followedTeacherIds.contains(teacher.id) ? "Bỏ theo dõi" : "Theo dõi giáo viên",
                            tint: store.followedTeacherIds.contains(teacher.id) ? DesignTokens.secondary : DesignTokens.primary
                        ) {
                            store.toggleFollow(teacherId: teacher.id)
                        }
                    }
                    .padding()
                    .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.xl))

                    VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                        Text("Các bộ bài giảng").font(.headline)
                        ForEach(courses) { course in
                            NavigationLink(value: AppDestination.course(course.id)) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Lớp \(course.gradeId)").font(.caption.weight(.semibold)).foregroundStyle(DesignTokens.primary)
                                        Text(course.title).font(.headline).foregroundStyle(DesignTokens.textPrimary)
                                        Text(course.description).font(.caption).foregroundStyle(DesignTokens.textSecondary).lineLimit(2)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(DesignTokens.textSecondary)
                                }
                                .padding()
                                .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.lg))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            } else {
                EmptyStateView(title: "Không tìm thấy giáo viên", message: "Hồ sơ giáo viên không tồn tại.")
                    .padding()
            }
        }
        .background(DesignTokens.background.ignoresSafeArea())
        .navigationTitle("Hồ sơ giáo viên")
    }
}
