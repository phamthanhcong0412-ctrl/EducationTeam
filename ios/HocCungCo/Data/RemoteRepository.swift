import Foundation

/// Proposed REST API implementation using URLSession + async/await + centralized baseURL.
/// Not called during mock demo mode; switch `AppConfig.dataSourceMode` to `.remote` when backend is deployed.
public final class RemoteRepository: LearningRepository, @unchecked Sendable {
    private let config: AppConfig
    private let session: URLSession
    private let keychain: KeychainStore
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    public init(
        config: AppConfig,
        session: URLSession = .shared,
        keychain: KeychainStore = KeychainStore()
    ) {
        self.config = config
        self.session = session
        self.keychain = keychain
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
        self.encoder = JSONEncoder()
        self.encoder.dateEncodingStrategy = .iso8601
    }

    private func makeRequest(path: String, method: String = "GET", queryItems: [URLQueryItem] = [], body: Data? = nil) throws -> URLRequest {
        guard var components = URLComponents(url: config.apiBaseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false) else {
            throw AppError.invalidResponse
        }
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let url = components.url else { throw AppError.invalidResponse }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        if body != nil {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = body
        }
        if let token = keychain.readToken() {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return req
    }

    private func perform<T: Decodable>(_ request: URLRequest) async throws -> T {
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw AppError.invalidResponse }
            switch http.statusCode {
            case 200...299:
                return try decoder.decode(T.self, from: data)
            case 403:
                throw AppError.forbiddenGroupContent
            case 404:
                throw AppError.notFound
            default:
                throw AppError.serverUnavailable
            }
        } catch let err as URLError where err.code == .notConnectedToInternet {
            throw AppError.offline
        } catch let err as AppError {
            throw err
        } catch {
            throw AppError.serverUnavailable
        }
    }

    public func fetchGrades() async throws -> [GradeLevel] {
        try await perform(try makeRequest(path: "grades"))
    }

    public func fetchSubjects(gradeId: Int?) async throws -> [Subject] {
        let items = gradeId.map { [URLQueryItem(name: "gradeId", value: String($0))] } ?? []
        return try await perform(try makeRequest(path: "subjects", queryItems: items))
    }

    public func fetchTeachers() async throws -> [Teacher] {
        try await perform(try makeRequest(path: "teachers"))
    }

    public func fetchTeacher(id: String) async throws -> Teacher {
        try await perform(try makeRequest(path: "teachers/\(id)"))
    }

    public func fetchCourses(teacherId: String?, gradeId: Int?, subjectId: String?) async throws -> [Course] {
        var q: [URLQueryItem] = []
        if let teacherId { q.append(URLQueryItem(name: "teacherId", value: teacherId)) }
        if let gradeId { q.append(URLQueryItem(name: "gradeId", value: String(gradeId))) }
        if let subjectId { q.append(URLQueryItem(name: "subjectId", value: subjectId)) }
        return try await perform(try makeRequest(path: "courses", queryItems: q))
    }

    public func fetchCourse(id: String) async throws -> (Course, [Chapter], [Lesson]) {
        struct CourseDetailDTO: Decodable {
            let course: Course
            let chapters: [Chapter]
            let lessons: [Lesson]
        }
        let dto: CourseDetailDTO = try await perform(try makeRequest(path: "courses/\(id)"))
        return (dto.course, dto.chapters, dto.lessons)
    }

    public func fetchLessons(filter: LessonFilter, joinedGroupIds: Set<String>, page: Int, pageSize: Int) async throws -> PaginatedResponse<Lesson> {
        var q: [URLQueryItem] = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "pageSize", value: String(pageSize))
        ]
        if !filter.query.isEmpty { q.append(URLQueryItem(name: "q", value: filter.query)) }
        if let gradeId = filter.gradeId { q.append(URLQueryItem(name: "gradeId", value: String(gradeId))) }
        if let subjectId = filter.subjectId { q.append(URLQueryItem(name: "subjectId", value: subjectId)) }
        if let teacherId = filter.teacherId { q.append(URLQueryItem(name: "teacherId", value: teacherId)) }
        return try await perform(try makeRequest(path: "lessons", queryItems: q))
    }

    public func fetchLesson(id: String, joinedGroupIds: Set<String>) async throws -> Lesson {
        try await perform(try makeRequest(path: "lessons/\(id)"))
    }

    public func fetchOutline(id: String) async throws -> Outline {
        try await perform(try makeRequest(path: "outlines/\(id)"))
    }

    public func fetchExercises(lessonId: String) async throws -> [Exercise] {
        try await perform(try makeRequest(path: "lessons/\(lessonId)/exercises"))
    }

    public func lookupStudyGroup(inviteCode: String, joinedGroupIds: Set<String>) async throws -> StudyGroup {
        let q = [URLQueryItem(name: "code", value: inviteCode)]
        return try await perform(try makeRequest(path: "groups/preview", queryItems: q))
    }

    public func joinStudyGroup(inviteCode: String) async throws -> StudyGroup {
        struct JoinPayload: Encodable { let inviteCode: String }
        let body = try encoder.encode(JoinPayload(inviteCode: inviteCode))
        return try await perform(try makeRequest(path: "me/groups/join", method: "POST", body: body))
    }

    public func syncLessonProgress(_ progress: LessonProgress) async throws {
        let body = try encoder.encode(progress)
        let req = try makeRequest(path: "me/lesson-progress/\(progress.lessonId)", method: "PUT", body: body)
        let (_, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw AppError.serverUnavailable
        }
    }
}
