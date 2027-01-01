import Foundation

/// Service layer following SwiftBaseApp pattern: static `class func` + `ServerRequest` + `HeaderService` + `ServerDataProvider`.
/// Supports `.mock` (with QA network simulation) and `.remote` modes from `BuildConfigEnum.dataSourceMode`.
class LearningService {

    class func getLessons(filter: LessonFilter,
                          joinedGroupIds: Set<String>,
                          complete: @escaping ([Lesson]) -> Void,
                          error: @escaping (ServerError) -> Void) {
        if BuildConfigEnum.dataSourceMode == .remote {
            let url = APIModule.learning.url + "lessons"
            let request = ServerRequest(url: url, httpMethod: .get, header: HeaderService().getHeader())
            ServerDataProvider.sharedInstance.executeCodable(request, decode: [Lesson].self) { result in
                switch result {
                case .success(let list): complete(list)
                case .failure(let err):  error(err)
                }
            }
            return
        }

        performMock(complete: {
            let query = filter.query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let filtered = MockCatalog.lessons.filter { lesson in
                guard AccessControl.isAccessible(lesson, joinedGroupIds: joinedGroupIds) else { return false }
                if let gradeId = filter.gradeId, lesson.gradeId != gradeId { return false }
                if let subjectId = filter.subjectId, lesson.subjectId != subjectId { return false }
                if let teacherId = filter.teacherId, lesson.teacherId != teacherId { return false }
                if filter.requireVideo && lesson.youtubeVideoId == nil && lesson.youtubeUnavailableNote == nil { return false }
                if filter.requireOutline && lesson.outlineId == nil { return false }
                if filter.requireExercise && lesson.exerciseSetId == nil { return false }
                if filter.requirePDF {
                    let outlineIsPDF = lesson.outlineId.flatMap { MockCatalog.outlines[$0]?.format == .pdf } ?? false
                    let hasPDFAttachment = lesson.attachments.contains(where: \.isPDF)
                    if !outlineIsPDF && !hasPDFAttachment { return false }
                }
                if !query.isEmpty {
                    let haystack = "\(lesson.title) \(lesson.summary)".lowercased()
                    if !haystack.contains(query) { return false }
                }
                return true
            }
            complete(filtered)
        }, error: error)
    }

    class func getTeachers(complete: @escaping ([Teacher]) -> Void,
                           error: @escaping (ServerError) -> Void) {
        if BuildConfigEnum.dataSourceMode == .remote {
            let url = APIModule.catalog.url + "teachers"
            let request = ServerRequest(url: url, httpMethod: .get, header: HeaderService().getHeader())
            ServerDataProvider.sharedInstance.executeCodable(request, decode: [Teacher].self) { result in
                switch result {
                case .success(let list): complete(list)
                case .failure(let err):  error(err)
                }
            }
            return
        }

        performMock(complete: { complete(MockCatalog.teachers) }, error: error)
    }

    class func lookupStudyGroup(inviteCode: String,
                                joinedGroupIds: Set<String>,
                                complete: @escaping (StudyGroup) -> Void,
                                error: @escaping (ServerError) -> Void) {
        if BuildConfigEnum.dataSourceMode == .remote {
            let url = APIModule.group.url + "lookup"
            let request = ServerRequest(
                url: url,
                httpMethod: .post,
                parameters: ["inviteCode": inviteCode],
                header: HeaderService().getHeader()
            )
            ServerDataProvider.sharedInstance.executeCodable(request, decode: StudyGroup.self) { result in
                switch result {
                case .success(let group): complete(group)
                case .failure(let err):   error(err)
                }
            }
            return
        }

        performMock(complete: {
            let normalized = inviteCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            guard let group = MockCatalog.studyGroups.first(where: { $0.inviteCode.uppercased() == normalized }) else {
                error(ServerError(message: EResponseErrorType.invalidInviteCode.message, errorCode: .invalidInviteCode))
                return
            }
            if group.isExpired {
                error(ServerError(message: EResponseErrorType.expiredInviteCode.message, errorCode: .expiredInviteCode))
                return
            }
            if joinedGroupIds.contains(group.id) {
                error(ServerError(message: EResponseErrorType.alreadyInGroup.message, errorCode: .alreadyInGroup))
                return
            }
            complete(group)
        }, error: error)
    }

    private class func performMock(complete: @escaping () -> Void,
                                   error: @escaping (ServerError) -> Void) {
        let mode = LearningStore.shared.simulationMode
        let delay: TimeInterval = (mode == .slow) ? 0.65 : 0.0
        let work = {
            switch mode {
            case .offline:
                error(ServerError(message: EResponseErrorType.offline.message, errorCode: .offline))
            case .error:
                error(ServerError(message: EResponseErrorType.notDefine.message, errorCode: .notDefine))
            case .normal, .slow:
                complete()
            }
        }
        if delay > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
        } else {
            work()
        }
    }
}
