import Foundation

/// Server response error codes matching SwiftBaseApp.
enum EResponseErrorType: Int {
    case notDefine = -1
    case success = 0
    case tokenInvalid = 4
    case tooManyFailedAttempts = 145
    case notAuthen = 401
    case forbidden = 403
    case notFound = 404
    case offline = -1009
    case invalidInviteCode = 1001
    case expiredInviteCode = 1002
    case alreadyInGroup = 1003
    case notPermission = 999

    var message: String {
        switch self {
        case .success:               return "Thành công"
        case .tokenInvalid:          return "Token không hợp lệ"
        case .tooManyFailedAttempts: return "Quá nhiều lần thử"
        case .notAuthen:             return "Phiên đăng nhập hết hạn"
        case .forbidden:             return "Nội dung này dành riêng cho thành viên nhóm học của cô."
        case .notFound:              return "Không tìm thấy nội dung yêu cầu."
        case .offline:               return "Hiện chưa có kết nối mạng. Con vẫn có thể mở tài liệu PDF đã tải trong Thư viện."
        case .invalidInviteCode:     return "Mã mời không đúng. Hãy kiểm tra lại chữ cái và dấu gạch ngang."
        case .expiredInviteCode:     return "Mã mời này đã hết hạn sử dụng."
        case .alreadyInGroup:        return "Con đã là thành viên của nhóm học này rồi."
        case .notPermission:         return "Không có quyền truy cập."
        case .notDefine:             return "Đã có sự cố kết nối. Hãy thử lại sau giây lát."
        }
    }
}
