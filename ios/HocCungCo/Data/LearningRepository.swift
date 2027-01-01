import Foundation

public struct LessonFilter: Equatable, Sendable {
    public var query: String = ""
    public var gradeId: Int? = nil
    public var subjectId: String? = nil
    public var teacherId: String? = nil
    public var requireVideo: Bool = false
    public var requireOutline: Bool = false
    public var requireExercise: Bool = false
    public var requirePDF: Bool = false

    public init(
        query: String = "",
        gradeId: Int? = nil,
        subjectId: String? = nil,
        teacherId: String? = nil,
        requireVideo: Bool = false,
        requireOutline: Bool = false,
        requireExercise: Bool = false,
        requirePDF: Bool = false
    ) {
        self.query = query
        self.gradeId = gradeId
        self.subjectId = subjectId
        self.teacherId = teacherId
        self.requireVideo = requireVideo
        self.requireOutline = requireOutline
        self.requireExercise = requireExercise
        self.requirePDF = requirePDF
    }
}

public protocol LearningRepository: Sendable {
    func fetchGrades() async throws -> [GradeLevel]
    func fetchSubjects(gradeId: Int?) async throws -> [Subject]
    func fetchTeachers() async throws -> [Teacher]
    func fetchTeacher(id: String) async throws -> Teacher
    func fetchCourses(teacherId: String?, gradeId: Int?, subjectId: String?) async throws -> [Course]
    func fetchCourse(id: String) async throws -> (Course, [Chapter], [Lesson])
    func fetchLessons(filter: LessonFilter, joinedGroupIds: Set<String>, page: Int, pageSize: Int) async throws -> PaginatedResponse<Lesson>
    func fetchLesson(id: String, joinedGroupIds: Set<String>) async throws -> Lesson
    func fetchOutline(id: String) async throws -> Outline
    func fetchExercises(lessonId: String) async throws -> [Exercise]
    func lookupStudyGroup(inviteCode: String, joinedGroupIds: Set<String>) async throws -> StudyGroup
    func joinStudyGroup(inviteCode: String) async throws -> StudyGroup
    func syncLessonProgress(_ progress: LessonProgress) async throws
}
