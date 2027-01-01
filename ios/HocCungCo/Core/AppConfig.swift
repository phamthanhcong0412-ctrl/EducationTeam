import Foundation
import Security

public enum DataSourceMode: String, Sendable {
    case mock
    case remote
}

public enum NetworkSimulationMode: String, CaseIterable, Identifiable, Sendable {
    case normal = "Bình thường"
    case slow = "Đang tải"
    case offline = "Mất mạng"
    case error = "Lỗi kết nối"
    public var id: String { rawValue }
}

public struct AppConfig: Sendable {
    /// Centralized API base URL — switch `dataSourceMode` to `.remote` when backend is live.
    public let apiBaseURL: URL
    public let dataSourceMode: DataSourceMode

    public static let demo = AppConfig(
        apiBaseURL: URL(string: "https://api.example-hoccungco.vn/v1")!,
        dataSourceMode: .mock
    )
}

public enum AppError: LocalizedError, Equatable, Sendable {
    case offline
    case serverUnavailable
    case invalidResponse
    case notFound
    case forbiddenGroupContent
    case invalidInviteCode
    case expiredInviteCode
    case alreadyInGroup
    case unsupportedDocumentFormat
    case corruptedFile

    public var errorDescription: String? {
        switch self {
        case .offline:
            return "Hiện chưa có kết nối mạng. Con vẫn có thể mở lại các tài liệu PDF đã tải trong Thư viện."
        case .serverUnavailable:
            return "Không thể kết nối tới máy chủ bài giảng lúc này. Hãy thử lại sau giây lát."
        case .invalidResponse:
            return "Dữ liệu trả về chưa hợp lệ."
        case .notFound:
            return "Không tìm thấy nội dung yêu cầu hoặc bài giảng đã được giáo viên gỡ."
        case .forbiddenGroupContent:
            return "Bài giảng này dành riêng cho thành viên nhóm học của cô."
        case .invalidInviteCode:
            return "Mã mời không đúng. Hãy kiểm tra lại chữ cái và dấu gạch ngang."
        case .expiredInviteCode:
            return "Mã mời này đã hết hạn sử dụng."
        case .alreadyInGroup:
            return "Con đã là thành viên của nhóm học này rồi."
        case .unsupportedDocumentFormat:
            return "Định dạng tệp chưa hỗ trợ đọc trực tiếp trong trình xem PDF."
        case .corruptedFile:
            return "Không thể mở tệp tài liệu do tệp bị lỗi."
        }
    }
}

/// Client-side access filtering mirroring mandatory backend authorization checks.
public enum AccessControl {
    public static func isAccessible(_ lesson: Lesson, joinedGroupIds: Set<String>) -> Bool {
        guard lesson.publicationStatus == .published else { return false }
        switch lesson.visibility {
        case .public:
            return true
        case .groupOnly:
            return !Set(lesson.allowedGroupIds).isDisjoint(with: joinedGroupIds)
        }
    }
}

/// Non-destructive Guest -> Student progress merger.
public enum ProgressMerger {
    public static func merge(
        guest: [String: LessonProgress],
        account: [String: LessonProgress]
    ) -> [String: LessonProgress] {
        var result = account
        for (lessonId, guestProgress) in guest {
            guard let existing = result[lessonId] else {
                result[lessonId] = guestProgress
                continue
            }
            let mergedScore: Int?
            if existing.bestExerciseScore != nil || guestProgress.bestExerciseScore != nil {
                mergedScore = max(existing.bestExerciseScore ?? 0, guestProgress.bestExerciseScore ?? 0)
            } else {
                mergedScore = nil
            }
            result[lessonId] = LessonProgress(
                lessonId: lessonId,
                videoPositionSeconds: max(existing.videoPositionSeconds, guestProgress.videoPositionSeconds),
                videoProgress: max(existing.videoProgress, guestProgress.videoProgress),
                isCompleted: existing.isCompleted || guestProgress.isCompleted,
                updatedAt: max(existing.updatedAt, guestProgress.updatedAt),
                bestExerciseScore: mergedScore,
                totalExercises: guestProgress.totalExercises ?? existing.totalExercises
            )
        }
        return result
    }
}

/// Minimal Keychain wrapper for storing auth tokens when real authentication is enabled.
public final class KeychainStore: Sendable {
    private let service = "vn.hoccungco.auth"

    public init() {}

    public func saveToken(_ token: String, account: String = "accessToken") {
        guard let data = token.data(using: .utf8) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
        var attributes = query
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(attributes as CFDictionary, nil)
    }

    public func readToken(account: String = "accessToken") -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    public func clearToken(account: String = "accessToken") {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}
