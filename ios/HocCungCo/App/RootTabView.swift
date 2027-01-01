import SwiftUI

/// 4-Tab root architecture preserving an independent NavigationStack path per tab.
public struct RootTabView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedTab: Int = 0
    @State private var homePath = NavigationPath()
    @State private var explorePath = NavigationPath()
    @State private var libraryPath = NavigationPath()
    @State private var profilePath = NavigationPath()

    public var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack(path: $homePath) {
                HomeView(path: $homePath)
                    .navigationDestination(for: AppDestination.self) { destinationView($0) }
            }
            .tabItem { Label("Trang chủ", systemImage: "house.fill") }
            .tag(0)

            NavigationStack(path: $explorePath) {
                ExploreView(path: $explorePath)
                    .navigationDestination(for: AppDestination.self) { destinationView($0) }
            }
            .tabItem { Label("Khám phá", systemImage: "safari.fill") }
            .tag(1)

            NavigationStack(path: $libraryPath) {
                LibraryView(path: $libraryPath)
                    .navigationDestination(for: AppDestination.self) { destinationView($0) }
            }
            .tabItem { Label("Thư viện", systemImage: "bookmark.fill") }
            .tag(2)

            NavigationStack(path: $profilePath) {
                ProfileView(path: $profilePath)
                    .navigationDestination(for: AppDestination.self) { destinationView($0) }
            }
            .tabItem { Label("Cá nhân", systemImage: "person.fill") }
            .tag(3)
        }
        .tint(DesignTokens.primary)
    }

    @ViewBuilder
    private func destinationView(_ destination: AppDestination) -> some View {
        switch destination {
        case .teacher(let id):
            TeacherProfileView(teacherId: id)
        case .course(let id):
            CourseDetailView(courseId: id)
        case .lesson(let id):
            LessonDetailView(lessonId: id)
        case .exercise(let id):
            ExerciseView(lessonId: id)
        case .joinGroup:
            JoinGroupView()
        }
    }
}
