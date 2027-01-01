import PDFKit
import SwiftUI
import WebKit

// 1. PrimaryButton
public struct PrimaryButton: View {
    public let title: String
    public var systemImage: String? = nil
    public var gradeBand: GradeBand = .middle
    public var tint: Color = DesignTokens.primary
    public var isDisabled: Bool = false
    public let action: () -> Void

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DesignTokens.Spacing.xs) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).font(.headline)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: DesignTokens.primaryButtonHeight(for: gradeBand))
            .padding(.horizontal, DesignTokens.Spacing.md)
            .background(isDisabled ? tint.opacity(0.45) : tint, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.md))
        }
        .disabled(isDisabled)
        .accessibilityAddTraits(.isButton)
    }
}

// 2. GradeSelector
public struct GradeSelector: View {
    @Binding public var selectedGradeId: Int

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DesignTokens.Spacing.xs) {
                ForEach(MockCatalog.grades) { grade in
                    let isSelected = grade.id == selectedGradeId
                    Button {
                        selectedGradeId = grade.id
                    } label: {
                        Text(grade.label)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(isSelected ? .white : DesignTokens.textPrimary)
                            .frame(minHeight: DesignTokens.minTouchTarget)
                            .padding(.horizontal, DesignTokens.Spacing.md)
                            .background(isSelected ? DesignTokens.primary : DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.md))
                            .overlay(
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.md)
                                    .stroke(DesignTokens.textPrimary.opacity(0.08), lineWidth: isSelected ? 0 : 1)
                            )
                    }
                    .accessibilityLabel("Chọn \(grade.label)")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.vertical, 2)
        }
    }
}

// 3. SubjectCard
public struct SubjectCard: View {
    public let subject: Subject
    public let lessonCount: Int
    public let gradeBand: GradeBand
    public let action: () -> Void

    public var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                Image(systemName: subject.sfSymbol)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Color(hex: subject.accentHex), in: RoundedRectangle(cornerRadius: 14))
                Spacer(minLength: 4)
                Text(subject.name)
                    .font(gradeBand == .early ? .headline : .subheadline.weight(.bold))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .multilineTextAlignment(.leading)
                Text("\(lessonCount) bài học")
                    .font(.caption)
                    .foregroundStyle(DesignTokens.textSecondary)
            }
            .frame(maxWidth: .infinity, minHeight: gradeBand == .early ? 124 : 104, alignment: .leading)
            .padding(DesignTokens.Spacing.md)
            .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.lg))
            .overlay(RoundedRectangle(cornerRadius: DesignTokens.Radius.lg).stroke(DesignTokens.textPrimary.opacity(0.08)))
        }
        .buttonStyle(.plain)
    }
}

// 4. TeacherCard
public struct TeacherCard: View {
    public let teacher: Teacher
    public let isFollowed: Bool
    public let onToggleFollow: () -> Void
    public let onOpenProfile: () -> Void

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            HStack(spacing: DesignTokens.Spacing.md) {
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 56, height: 56)
                    .foregroundStyle(DesignTokens.primary)

                VStack(alignment: .leading, spacing: 4) {
                    Text(teacher.isPrimary ? "Giáo viên chính" : "Giáo viên minh họa")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(DesignTokens.primary)
                    Text(teacher.name)
                        .font(.headline)
                        .foregroundStyle(DesignTokens.textPrimary)
                    Text(teacher.title)
                        .font(.caption)
                        .foregroundStyle(DesignTokens.textSecondary)
                        .lineLimit(2)
                }
                Spacer()
            }
            HStack(spacing: DesignTokens.Spacing.xs) {
                Button("Xem hồ sơ", action: onOpenProfile)
                    .font(.subheadline.weight(.semibold))
                    .frame(minHeight: DesignTokens.minTouchTarget)
                    .padding(.horizontal, DesignTokens.Spacing.md)
                    .background(DesignTokens.background, in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(DesignTokens.textPrimary)
                Button(isFollowed ? "Đang theo dõi" : "Theo dõi", action: onToggleFollow)
                    .font(.subheadline.weight(.semibold))
                    .frame(minHeight: DesignTokens.minTouchTarget)
                    .padding(.horizontal, DesignTokens.Spacing.md)
                    .background(isFollowed ? DesignTokens.secondary.opacity(0.16) : DesignTokens.primary, in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(isFollowed ? DesignTokens.secondary : .white)
            }
        }
        .padding(DesignTokens.Spacing.md)
        .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.xl))
        .overlay(RoundedRectangle(cornerRadius: DesignTokens.Radius.xl).stroke(DesignTokens.textPrimary.opacity(0.08)))
    }
}

// 5. ProgressIndicatorView
public struct ProgressIndicatorView: View {
    public let value: Double
    public var label: String? = nil
    public var isCompleted: Bool = false

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let label {
                HStack {
                    Text(label).font(.caption).foregroundStyle(DesignTokens.textSecondary)
                    Spacer()
                    Text("\(Int(min(1, max(0, value)) * 100))%").font(.caption.weight(.semibold)).monospacedDigit()
                }
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(DesignTokens.textPrimary.opacity(0.08))
                    Capsule()
                        .fill(isCompleted ? DesignTokens.secondary : DesignTokens.primary)
                        .frame(width: geo.size.width * CGFloat(min(1, max(0, value))))
                }
            }
            .frame(height: 8)
        }
    }
}

// 6. LessonCard
public struct LessonCard: View {
    public let lesson: Lesson
    public let teacherName: String
    public let subjectName: String
    public let progress: LessonProgress?
    public let isSaved: Bool
    public let gradeBand: GradeBand
    public let onOpen: () -> Void
    public let onToggleSave: () -> Void

    public var body: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
            HStack(alignment: .top, spacing: DesignTokens.Spacing.sm) {
                Button(action: onOpen) {
                    VStack(alignment: .leading, spacing: 6) {
                        if lesson.visibility == .groupOnly {
                            Label("Nội dung nhóm", systemImage: "lock.fill")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(DesignTokens.primary)
                        }
                        Text(lesson.title)
                            .font(gradeBand == .early ? .headline : .body.weight(.semibold))
                            .foregroundStyle(DesignTokens.textPrimary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        Text("\(teacherName) · \(subjectName) · Lớp \(lesson.gradeId)")
                            .font(.caption)
                            .foregroundStyle(DesignTokens.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)

                Button(action: onToggleSave) {
                    Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(isSaved ? DesignTokens.primary : DesignTokens.textSecondary)
                        .frame(width: DesignTokens.minTouchTarget, height: DesignTokens.minTouchTarget)
                }
                .accessibilityLabel(isSaved ? "Bỏ lưu bài học" : "Lưu bài học")
            }

            if let progress {
                if progress.isCompleted {
                    Label("Đã hoàn thành", systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(DesignTokens.secondary)
                } else if progress.videoProgress > 0 {
                    ProgressIndicatorView(value: progress.videoProgress, label: "Đang học")
                }
            }
        }
        .padding(DesignTokens.Spacing.md)
        .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.lg))
        .overlay(RoundedRectangle(cornerRadius: DesignTokens.Radius.lg).stroke(DesignTokens.textPrimary.opacity(0.08)))
    }
}

// 7. FilterChip
public struct FilterChip: View {
    public let title: String
    public let onRemove: () -> Void

    public var body: some View {
        Button(action: onRemove) {
            HStack(spacing: 6) {
                Text(title).font(.caption.weight(.semibold))
                Image(systemName: "xmark.circle.fill").font(.caption)
            }
            .foregroundStyle(DesignTokens.primary)
            .padding(.horizontal, 12)
            .frame(minHeight: 36)
            .background(DesignTokens.primary.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
        }
        .accessibilityLabel("Xóa bộ lọc \(title)")
    }
}

// 8. AttachmentRow
public struct AttachmentRow: View {
    public let attachment: Attachment
    public let isDownloaded: Bool
    public let onOpen: () -> Void
    public let onDownload: () -> Void

    public var body: some View {
        HStack(spacing: DesignTokens.Spacing.sm) {
            Image(systemName: attachment.isPDF ? "doc.richtext.fill" : "doc.text.fill")
                .font(.title3)
                .foregroundStyle(attachment.isPDF ? DesignTokens.primary : DesignTokens.accent)
                .frame(width: 44, height: 44)
                .background(DesignTokens.background, in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 2) {
                Text(attachment.title).font(.subheadline.weight(.semibold)).foregroundStyle(DesignTokens.textPrimary)
                Text("\(attachment.fileSize) · \(isDownloaded ? "Đã tải offline" : attachment.allowDownload ? "Cho phép tải" : "Chỉ đọc trực tuyến")")
                    .font(.caption).foregroundStyle(DesignTokens.textSecondary)
            }
            Spacer()
            Button("Mở", action: onOpen)
                .font(.subheadline.weight(.semibold))
                .frame(minWidth: 44, minHeight: 44)
            if attachment.allowDownload {
                Button(action: onDownload) {
                    Image(systemName: isDownloaded ? "checkmark.circle.fill" : "arrow.down.circle")
                        .foregroundStyle(isDownloaded ? DesignTokens.secondary : DesignTokens.primary)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(isDownloaded ? "Đã tải về máy" : "Tải tài liệu")
            }
        }
        .padding(DesignTokens.Spacing.sm)
        .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.md))
    }
}

// 9. EmptyStateView
public struct EmptyStateView: View {
    public let title: String
    public let message: String
    public var actionTitle: String? = nil
    public var onAction: (() -> Void)? = nil

    public var body: some View {
        VStack(spacing: DesignTokens.Spacing.sm) {
            Image(systemName: "books.vertical")
                .font(.system(size: 42))
                .foregroundStyle(DesignTokens.primary.opacity(0.75))
            Text(title).font(.headline).foregroundStyle(DesignTokens.textPrimary)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(DesignTokens.textSecondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let onAction {
                PrimaryButton(title: actionTitle, action: onAction)
                    .frame(maxWidth: 240)
                    .padding(.top, DesignTokens.Spacing.xs)
            }
        }
        .padding(DesignTokens.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.xl))
    }
}

// 10. ErrorStateView
public struct ErrorStateView: View {
    public let error: AppError
    public let onRetry: () -> Void

    public var body: some View {
        VStack(spacing: DesignTokens.Spacing.sm) {
            Image(systemName: error == .offline ? "wifi.slash" : "exclamationmark.triangle.fill")
                .font(.system(size: 40))
                .foregroundStyle(error == .offline ? DesignTokens.accent : .red)
            Text(error == .offline ? "Không có kết nối mạng" : "Đã có sự cố xảy ra")
                .font(.headline)
            Text(error.localizedDescription)
                .font(.subheadline)
                .foregroundStyle(DesignTokens.textSecondary)
                .multilineTextAlignment(.center)
            PrimaryButton(title: "Thử lại", systemImage: "arrow.clockwise", action: onRetry)
                .frame(maxWidth: 220)
                .padding(.top, DesignTokens.Spacing.xs)
        }
        .padding(DesignTokens.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.xl))
    }
}

// 11. LoadingSkeletonView
public struct LoadingSkeletonView: View {
    public var count: Int = 3

    public var body: some View {
        VStack(spacing: DesignTokens.Spacing.md) {
            ForEach(0..<count, id: \.self) { _ in
                RoundedRectangle(cornerRadius: DesignTokens.Radius.lg)
                    .fill(DesignTokens.surface)
                    .frame(height: 108)
                    .redacted(reason: .placeholder)
            }
        }
        .accessibilityLabel("Đang tải dữ liệu")
    }
}

// 12. YouTubePlayerView (Official YouTube embed via WKWebView, respects embed rules, never fakes seek)
public struct YouTubePlayerView: View {
    public let videoId: String?
    public let unavailableNote: String?
    public let isOffline: Bool

    public var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: DesignTokens.Radius.lg)
                .fill(Color(hex: "#151A2E"))
            if isOffline {
                VStack(spacing: 8) {
                    Image(systemName: "wifi.slash").font(.title2).foregroundStyle(DesignTokens.accent)
                    Text("Cần mạng để phát video YouTube").font(.headline).foregroundStyle(.white)
                    Text("Ứng dụng không hỗ trợ tải video YouTube. Con vẫn đọc được tài liệu PDF đã tải.")
                        .font(.caption).foregroundStyle(.white.opacity(0.8)).multilineTextAlignment(.center)
                }
                .padding()
            } else if let videoId, !videoId.isEmpty {
                YouTubeWKWebView(videoId: videoId)
                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.lg))
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "play.slash.fill").font(.title2).foregroundStyle(DesignTokens.accent)
                    Text("Video chưa khả dụng").font(.headline).foregroundStyle(.white)
                    Text(unavailableNote ?? "Bài giảng minh họa này chưa liên kết mã video YouTube chính thức.")
                        .font(.caption).foregroundStyle(.white.opacity(0.8)).multilineTextAlignment(.center)
                }
                .padding()
            }
        }
        .aspectRatio(16 / 9, contentMode: .fit)
    }
}

private struct YouTubeWKWebView: UIViewRepresentable {
    let videoId: String

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.isScrollEnabled = false
        webView.backgroundColor = .clear
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // Official youtube-nocookie.com embed URL without ad blocking or control tampering
        guard let url = URL(string: "https://www.youtube-nocookie.com/embed/\(videoId)?playsinline=1&rel=0") else { return }
        if uiView.url != url {
            uiView.load(URLRequest(url: url))
        }
    }
}

// 13. PDFReaderView (Native PDFKit with zoom & page number display)
public struct PDFReaderView: View {
    public let url: URL
    @State private var currentPage: Int = 1
    @State private var totalPages: Int = 1

    public var body: some View {
        VStack(spacing: 0) {
            PDFKitRepresentable(url: url, currentPage: $currentPage, totalPages: $totalPages)
            HStack {
                Text("Trang \(currentPage) / \(totalPages)")
                    .font(.footnote.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(DesignTokens.textSecondary)
                Spacer()
                Text("Chụm hai ngón để phóng to")
                    .font(.caption)
                    .foregroundStyle(DesignTokens.textSecondary)
            }
            .padding()
            .background(DesignTokens.surface)
        }
    }
}

private struct PDFKitRepresentable: UIViewRepresentable {
    let url: URL
    @Binding var currentPage: Int
    @Binding var totalPages: Int

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        if let doc = PDFDocument(url: url) {
            view.document = doc
            DispatchQueue.main.async { totalPages = max(1, doc.pageCount) }
        }
        NotificationCenter.default.addObserver(
            forName: .PDFViewPageChanged,
            object: view,
            queue: .main
        ) { _ in
            if let page = view.currentPage, let doc = view.document {
                currentPage = doc.index(for: page) + 1
            }
        }
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {}
}

// 14. ExerciseOptionView (Conveys state via icon + border + label, never hue alone)
public struct ExerciseOptionView: View {
    public enum VisualState { case idle, selected, correct, wrong }
    public let title: String
    public let state: VisualState
    public let action: () -> Void

    public var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .multilineTextAlignment(.leading)
                Spacer()
                switch state {
                case .correct:
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(DesignTokens.secondary)
                case .wrong:
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
                case .selected:
                    Image(systemName: "largecircle.fill.circle").foregroundStyle(DesignTokens.primary)
                case .idle:
                    Image(systemName: "circle").foregroundStyle(DesignTokens.textSecondary.opacity(0.4))
                }
            }
            .padding(DesignTokens.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(backgroundColor, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.md))
            .overlay(RoundedRectangle(cornerRadius: DesignTokens.Radius.md).stroke(borderColor, lineWidth: 2))
        }
        .buttonStyle(.plain)
    }

    private var borderColor: Color {
        switch state {
        case .idle: return DesignTokens.textPrimary.opacity(0.1)
        case .selected: return DesignTokens.primary
        case .correct: return DesignTokens.secondary
        case .wrong: return .red
        }
    }

    private var backgroundColor: Color {
        switch state {
        case .idle: return DesignTokens.surface
        case .selected: return DesignTokens.primary.opacity(0.1)
        case .correct: return DesignTokens.secondary.opacity(0.12)
        case .wrong: return Color.red.opacity(0.08)
        }
    }
}

// MARK: - SwiftUI Previews for Reusable Components
#Preview("PrimaryButton & GradeSelector") {
    VStack(spacing: 16) {
        GradeSelector(selectedGradeId: .constant(3))
        PrimaryButton(title: "Bắt đầu học", systemImage: "play.fill", gradeBand: .early) {}
        ExerciseOptionView(title: "42", state: .correct) {}
    }
    .padding()
    .background(DesignTokens.background)
}

#Preview("Lesson & Teacher Cards") {
    VStack(spacing: 16) {
        TeacherCard(teacher: MockCatalog.teachers[0], isFollowed: true, onToggleFollow: {}, onOpenProfile: {})
        LessonCard(
            lesson: MockCatalog.lessons[4],
            teacherName: "Cô Nguyễn Thị Lan",
            subjectName: "Toán",
            progress: LessonProgress(lessonId: "l3-toan-1", videoPositionSeconds: 90, videoProgress: 0.4, isCompleted: false, updatedAt: Date()),
            isSaved: true,
            gradeBand: .middle,
            onOpen: {},
            onToggleSave: {}
        )
    }
    .padding()
    .background(DesignTokens.background)
}
