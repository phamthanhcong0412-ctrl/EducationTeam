import SwiftUI

public struct LessonDetailView: View {
    @EnvironmentObject private var store: AppStore
    public let lessonId: String

    @State private var segment: Int = 0 // 0: Nội dung, 1: Đề cương, 2: Luyện tập
    @State private var presentedPDFURL: URL? = nil
    @State private var documentAlertMessage: String? = nil

    public var body: some View {
        ScrollView {
            if let lesson = MockCatalog.lessons.first(where: { $0.id == lessonId && AccessControl.isAccessible($0, joinedGroupIds: store.joinedGroupIds) }) {
                let outline = lesson.outlineId.flatMap { MockCatalog.outlines[$0] }
                let exercises = lesson.exerciseSetId.flatMap { MockCatalog.exercises[$0] } ?? []
                let isCompleted = store.progressMap[lesson.id]?.isCompleted ?? false

                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    if lesson.youtubeVideoId != nil || lesson.youtubeUnavailableNote != nil {
                        YouTubePlayerView(
                            videoId: lesson.youtubeVideoId,
                            unavailableNote: lesson.youtubeUnavailableNote,
                            isOffline: store.simulationMode == .offline
                        )
                    }

                    Text(lesson.title).font(.title2.bold())
                    Text("Lớp \(lesson.gradeId) · \(MockCatalog.teachers.first(where: { $0.id == lesson.teacherId })?.name ?? "")")
                        .font(.subheadline)
                        .foregroundStyle(DesignTokens.textSecondary)

                    PrimaryButton(
                        title: isCompleted ? "Bỏ đánh dấu đã học" : "Đánh dấu đã học",
                        systemImage: isCompleted ? "checkmark.circle.fill" : "checkmark.circle",
                        gradeBand: store.gradeBand,
                        tint: isCompleted ? DesignTokens.secondary : DesignTokens.primary
                    ) {
                        store.toggleLessonCompleted(lessonId: lesson.id)
                    }

                    Picker("Chi tiết bài học", selection: $segment) {
                        Text("Nội dung").tag(0)
                        Text("Đề cương").tag(1)
                        Text("Luyện tập").tag(2)
                    }
                    .pickerStyle(.segmented)

                    if segment == 0 {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Tóm tắt").font(.headline)
                            Text(lesson.summary).font(.body).foregroundStyle(DesignTokens.textSecondary)

                            if !lesson.objectives.isEmpty {
                                Text("Mục tiêu bài học").font(.headline).padding(.top, 6)
                                ForEach(lesson.objectives, id: \.self) { obj in
                                    Label(obj, systemImage: "checkmark.circle.fill")
                                        .font(.subheadline)
                                        .foregroundStyle(DesignTokens.textPrimary)
                                }
                            }

                            if !lesson.attachments.isEmpty {
                                Text("Tài liệu đính kèm").font(.headline).padding(.top, 6)
                                ForEach(lesson.attachments) { att in
                                    AttachmentRow(
                                        attachment: att,
                                        isDownloaded: store.downloadedDocumentIds.contains(att.id),
                                        onOpen: { openAttachment(att) },
                                        onDownload: { downloadAttachment(att) }
                                    )
                                }
                            }
                        }
                        .padding()
                        .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.xl))
                    } else if segment == 1 {
                        if let outline {
                            switch outline.format {
                            case .structured:
                                VStack(alignment: .leading, spacing: 14) {
                                    Text(outline.title).font(.headline)
                                    ForEach(outline.structuredContent ?? [], id: \.heading) { section in
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(section.heading).font(.subheadline.weight(.bold))
                                            ForEach(section.bullets, id: \.self) { b in
                                                Text("• \(b)").font(.body)
                                            }
                                            if let ex = section.example {
                                                Text("Ví dụ: \(ex)")
                                                    .font(.subheadline)
                                                    .padding(10)
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                    .background(DesignTokens.background, in: RoundedRectangle(cornerRadius: 12))
                                            }
                                        }
                                    }
                                }
                                .padding()
                                .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.xl))
                            case .pdf:
                                VStack(alignment: .leading, spacing: 12) {
                                    Text(outline.title).font(.headline)
                                    Text("Đề cương định dạng PDF (\(outline.fileSize ?? "510 KB")).")
                                        .font(.subheadline).foregroundStyle(DesignTokens.textSecondary)
                                    PrimaryButton(title: "Mở đọc PDF bằng PDFKit", systemImage: "doc.richtext.fill") {
                                        if let url = try? SamplePDFGenerator.ensureSamplePDF(documentId: outline.id, title: outline.title) {
                                            presentedPDFURL = url
                                        }
                                    }
                                }
                                .padding()
                                .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.xl))
                            case .docx:
                                EmptyStateView(
                                    title: "Định dạng Word (.docx) chưa đọc trực tiếp",
                                    message: "Tệp Word sẽ được mở bằng QuickLook hoặc ứng dụng hỗ trợ bên ngoài."
                                )
                            case .none:
                                EmptyStateView(title: "Chưa có đề cương", message: "Bài học này chưa có đề cương riêng.")
                            }
                        } else {
                            EmptyStateView(title: "Chưa có đề cương", message: "Bài học này chưa có đề cương riêng.")
                        }
                    } else {
                        if exercises.isEmpty {
                            EmptyStateView(title: "Chưa có bài luyện tập", message: "Cô giáo chưa gắn bộ câu hỏi cho bài giảng này.")
                        } else {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Luyện tập (\(exercises.count) câu hỏi)").font(.headline)
                                Text("Không giới hạn thời gian. Sau 2 lần sai liên tiếp sẽ có gợi ý của cô.")
                                    .font(.subheadline).foregroundStyle(DesignTokens.textSecondary)
                                NavigationLink(value: AppDestination.exercise(lesson.id)) {
                                    Text("Bắt đầu luyện tập")
                                        .font(.headline)
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: .infinity, minHeight: DesignTokens.primaryButtonHeight(for: store.gradeBand))
                                        .background(DesignTokens.secondary, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.md))
                                }
                                .accessibilityIdentifier("start_exercise_button")
                            }
                            .padding()
                            .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.xl))
                        }
                    }
                }
                .padding()
            } else {
                EmptyStateView(title: "Bài học không khả dụng", message: "Bài giảng đã bị gỡ hoặc thuộc nhóm riêng.")
                    .padding()
            }
        }
        .background(DesignTokens.background.ignoresSafeArea())
        .navigationTitle("Bài học")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    store.toggleSave(lessonId: lessonId)
                } label: {
                    Image(systemName: store.savedLessonIds.contains(lessonId) ? "bookmark.fill" : "bookmark")
                }
                .accessibilityIdentifier("lesson_save_button")
            }
        }
        .sheet(isPresented: Binding(get: { presentedPDFURL != nil }, set: { if !$0 { presentedPDFURL = nil } })) {
            if let url = presentedPDFURL {
                NavigationStack {
                    PDFReaderView(url: url)
                        .navigationTitle("Trình đọc PDF")
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Đóng") { presentedPDFURL = nil }
                            }
                        }
                }
            }
        }
        .alert("Thông báo tài liệu", isPresented: Binding(get: { documentAlertMessage != nil }, set: { if !$0 { documentAlertMessage = nil } })) {
            Button("Đã hiểu", role: .cancel) {}
        } message: {
            Text(documentAlertMessage ?? "")
        }
    }

    private func openAttachment(_ att: Attachment) {
        if att.isBrokenDemo {
            documentAlertMessage = AppError.corruptedFile.localizedDescription
            return
        }
        if store.simulationMode == .offline && !store.downloadedDocumentIds.contains(att.id) {
            documentAlertMessage = AppError.offline.localizedDescription
            return
        }
        if !att.isPDF {
            documentAlertMessage = AppError.unsupportedDocumentFormat.localizedDescription
            return
        }
        if let url = try? SamplePDFGenerator.ensureSamplePDF(documentId: att.id, title: att.title) {
            presentedPDFURL = url
        }
    }

    private func downloadAttachment(_ att: Attachment) {
        guard att.allowDownload, !att.isBrokenDemo else { return }
        if att.isPDF {
            _ = try? SamplePDFGenerator.ensureSamplePDF(documentId: att.id, title: att.title)
        }
        store.markDownloaded(documentId: att.id)
    }
}
