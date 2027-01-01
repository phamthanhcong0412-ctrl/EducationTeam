import React, { useEffect, useState } from 'react';
import {
  ArrowLeft,
  ArrowRight,
  Bookmark,
  BookOpenCheck,
  CheckCircle2,
  FileText,
  FileWarning,
  Lock,
} from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { CHAPTERS, COURSES, EXERCISES, LESSONS, OUTLINES, SUBJECTS, TEACHERS } from '../data/mockCatalog';
import { isLessonAccessibleToStudent } from '../data/domainLogic';
import {
  ContentVisibility,
  GradeBand,
  NetworkSimulationMode,
  OutlineFormat,
  getGradeBand,
} from '../models/types';
import {
  AttachmentRow,
  AudioGuideButton,
  EmptyStateView,
  PrimaryButton,
  ProgressIndicator,
  YouTubePlayerView,
} from '../components/DesignSystem';
import { DocumentReaderModal, DocumentViewerItem } from './DocumentReaderModal';
import { speakVietnameseGuide, stopVietnameseGuide } from '../services/speechGuide';
import { triggerPdfFileDownload } from '../services/pdfBuilder';

export function LessonDetailScreen({
  lessonId,
  initialSegment = 'content',
}: {
  lessonId: string;
  initialSegment?: 'content' | 'outline' | 'exercise';
}) {
  const {
    state,
    popRoute,
    pushRoute,
    toggleSaveLesson,
    toggleLessonCompleted,
    updateVideoProgress,
    toggleDownloadedAttachment,
  } = useAppState();

  const [segment, setSegment] = useState<'content' | 'outline' | 'exercise'>(initialSegment);
  const [activeDoc, setActiveDoc] = useState<DocumentViewerItem | null>(null);
  const [speaking, setSpeaking] = useState(false);

  useEffect(() => () => stopVietnameseGuide(), []);

  const lesson = LESSONS.find((l) => l.id === lessonId);
  if (!lesson || !isLessonAccessibleToStudent(lesson, state.joinedGroupIds)) {
    return (
      <div className="py-10">
        <EmptyStateView
          title="Bài giảng không khả dụng"
          description="Bài giảng này có thể đã bị giáo viên gỡ hoặc yêu cầu tham gia nhóm học của cô."
          actionLabel="Quay lại"
          onAction={popRoute}
        />
      </div>
    );
  }

  const teacher = TEACHERS.find((t) => t.id === lesson.teacherId);
  const subject = SUBJECTS.find((s) => s.id === lesson.subjectId);
  const course = COURSES.find((c) => c.id === lesson.courseId);
  const chapter = CHAPTERS.find((ch) => ch.id === lesson.chapterId);
  const outline = lesson.outlineId ? OUTLINES[lesson.outlineId] : undefined;
  const exercises = lesson.exerciseSetId ? EXERCISES[lesson.exerciseSetId] || [] : [];

  const isSaved = state.savedLessonIds.includes(lesson.id);
  const progress = state.progressMap[lesson.id];
  const isCompleted = Boolean(progress?.isCompleted);
  const isOffline = state.settings.networkMode === NetworkSimulationMode.Offline;
  const gradeBand = getGradeBand(state.profile.gradeId);
  const isEarly = gradeBand === GradeBand.Early;

  // Previous & Next accessible lessons within the same course
  const courseLessons = LESSONS.filter(
    (l) => l.courseId === lesson.courseId && isLessonAccessibleToStudent(l, state.joinedGroupIds)
  ).sort((a, b) => a.order - b.order);
  const currentIdx = courseLessons.findIndex((l) => l.id === lesson.id);
  const prevLesson = currentIdx > 0 ? courseLessons[currentIdx - 1] : null;
  const nextLesson =
    currentIdx >= 0 && currentIdx < courseLessons.length - 1
      ? courseLessons[currentIdx + 1]
      : null;

  const handleSpeakGuide = () => {
    if (speaking) {
      stopVietnameseGuide();
      setSpeaking(false);
      return;
    }
    const text = lesson.audioGuideText || `${lesson.title}. ${lesson.summary}`;
    speakVietnameseGuide(text, state.settings.soundEnabled, setSpeaking);
  };

  const handleDownloadAttachment = (doc: DocumentViewerItem) => {
    if (!doc.allowDownload || doc.isBrokenDemo) return;
    toggleDownloadedAttachment(doc.id, true);
    if (doc.mimeType === 'application/pdf') {
      triggerPdfFileDownload(doc.id, doc.title, doc.pages || []);
    }
  };

  return (
    <div className="space-y-6 pb-10">
      {/* Top Navigation Bar: Back + Save */}
      <div className="flex items-center justify-between gap-3">
        <button
          type="button"
          onClick={popRoute}
          className="min-h-[44px] px-3.5 rounded-2xl bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 inline-flex items-center gap-2 text-sm font-semibold text-[#202640] dark:text-[#F3F5FD] cursor-pointer"
        >
          <ArrowLeft size={18} />
          <span>Quay lại</span>
        </button>

        <button
          type="button"
          onClick={() => toggleSaveLesson(lesson.id)}
          aria-pressed={isSaved}
          className={`min-h-[44px] px-4 rounded-2xl inline-flex items-center gap-2 text-sm font-semibold border transition-colors cursor-pointer ${
            isSaved
              ? 'bg-[#4F63E6]/12 border-[#4F63E6]/30 text-[#3F52D6] dark:text-[#A6B2FF]'
              : 'bg-white dark:bg-[#1A2035] border-[#202640]/10 dark:border-white/10 text-[#202640] dark:text-[#F3F5FD]'
          }`}
        >
          <Bookmark size={18} className={isSaved ? 'fill-current' : ''} />
          <span>{isSaved ? 'Đã lưu' : 'Lưu bài'}</span>
        </button>
      </div>

      {/* 16:9 YouTube Player (if lesson has video slot) */}
      <YouTubePlayerView
        lesson={lesson}
        isOffline={isOffline}
        onRecordWatchCheckIn={() => updateVideoProgress(lesson.id, 60, 0.25)}
      />

      {/* Title & Metadata Header */}
      <section className="space-y-3">
        {lesson.visibility === ContentVisibility.GroupOnly && (
          <div className="inline-flex items-center gap-1.5 text-xs font-semibold text-[#4F63E6] dark:text-[#8190F7]">
            <Lock size={14} />
            <span>Bài giảng riêng cho nhóm học</span>
          </div>
        )}

        <h1 className="font-display font-bold text-2xl sm:text-3xl text-[#202640] dark:text-[#F3F5FD] leading-tight">
          {lesson.title}
        </h1>

        {/* Unboxed clean metadata */}
        <div className="text-sm text-[#687089] dark:text-[#A5AEC8] flex flex-wrap items-center gap-x-2 gap-y-1">
          {teacher && (
            <button
              type="button"
              onClick={() => pushRoute({ screen: 'teacher', teacherId: teacher.id })}
              className="font-semibold text-[#4F63E6] dark:text-[#8190F7] hover:underline cursor-pointer"
            >
              {teacher.name}
            </button>
          )}
          <span aria-hidden="true">·</span>
          <span>{subject?.name}</span>
          <span aria-hidden="true">·</span>
          <span>Lớp {lesson.gradeId}</span>
          {chapter && (
            <>
              <span aria-hidden="true">·</span>
              <button
                type="button"
                onClick={() => course && pushRoute({ screen: 'course', courseId: course.id })}
                className="hover:underline cursor-pointer text-left"
              >
                {chapter.title}
              </button>
            </>
          )}
        </div>

        {/* Audio guide for Grades 1-2 */}
        {isEarly && (
          <div className="pt-1">
            <AudioGuideButton
              speaking={speaking}
              onClick={handleSpeakGuide}
              label="Nghe cô đọc tóm tắt bài học"
            />
          </div>
        )}

        {/* Separate Video Watch Progress vs Explicit Manual Completion Button */}
        <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-4 sm:p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div className="space-y-2 flex-1">
            <div className="flex items-center gap-2 text-sm font-semibold text-[#202640] dark:text-[#F3F5FD]">
              {isCompleted ? (
                <>
                  <CheckCircle2 size={20} className="text-[#22A99A]" />
                  <span className="text-[#177A6F] dark:text-[#4AD6C6]">
                    Con đã đánh dấu hoàn thành bài này
                  </span>
                </>
              ) : (
                <span>Trạng thái bài học: {progress ? 'Đang học' : 'Chưa hoàn thành'}</span>
              )}
            </div>
            {progress && progress.videoProgress > 0 && (
              <div className="max-w-xs">
                <ProgressIndicator
                  value={progress.videoProgress}
                  label="Tiến độ mở xem video (riêng với hoàn thành)"
                />
              </div>
            )}
          </div>

          <PrimaryButton
            variant={isCompleted ? 'outline' : 'secondary'}
            gradeBand={gradeBand}
            onClick={() => toggleLessonCompleted(lesson.id)}
          >
            <CheckCircle2 size={18} />
            <span>{isCompleted ? 'Bỏ đánh dấu đã học' : 'Đánh dấu đã học'}</span>
          </PrimaryButton>
        </div>
      </section>

      {/* Segmented Control: Nội dung | Đề cương | Luyện tập */}
      <div
        role="tablist"
        aria-label="Nội dung chi tiết bài học"
        className="grid grid-cols-3 p-1.5 rounded-2xl bg-[#EFF2FA] dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 max-w-xl"
      >
        {(
          [
            { key: 'content', label: 'Nội dung' },
            { key: 'outline', label: 'Đề cương' },
            { key: 'exercise', label: 'Luyện tập' },
          ] as const
        ).map((tab) => (
          <button
            key={tab.key}
            type="button"
            role="tab"
            aria-selected={segment === tab.key}
            onClick={() => setSegment(tab.key)}
            className={`min-h-[44px] rounded-xl text-sm font-semibold transition-all cursor-pointer whitespace-nowrap ${
              segment === tab.key
                ? 'bg-white dark:bg-[#2A3252] text-[#202640] dark:text-[#F3F5FD] shadow-sm'
                : 'text-[#687089] dark:text-[#A5AEC8] hover:text-[#202640] dark:hover:text-white'
            }`}
          >
            {tab.label}
          </button>
        ))}
      </div>

      {/* Segment 1: Nội dung */}
      {segment === 'content' && (
        <div className="space-y-6">
          <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 space-y-5">
            <div>
              <h2 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
                Tóm tắt bài học
              </h2>
              <p className="text-sm sm:text-base text-[#687089] dark:text-[#A5AEC8] mt-2 leading-relaxed">
                {lesson.summary}
              </p>
            </div>

            {lesson.objectives.length > 0 && (
              <div className="pt-4 border-t border-[#202640]/6 dark:border-white/8">
                <h3 className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD] mb-2.5">
                  Mục tiêu cần đạt
                </h3>
                <ul className="space-y-2 text-sm sm:text-base text-[#202640]/90 dark:text-[#F3F5FD]/90">
                  {lesson.objectives.map((obj, idx) => (
                    <li key={idx} className="flex items-start gap-2.5">
                      <CheckCircle2 size={18} className="text-[#22A99A] shrink-0 mt-0.5" />
                      <span>{obj}</span>
                    </li>
                  ))}
                </ul>
              </div>
            )}
          </div>

          {/* Attachments List */}
          <div className="space-y-3">
            <h2 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
              Tài liệu đính kèm ({lesson.attachments.length})
            </h2>
            {lesson.attachments.length === 0 ? (
              <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-2xl p-5 text-sm text-[#687089] dark:text-[#A5AEC8]">
                Bài học này chưa có tệp đính kèm thêm. Con có thể xem mục Đề cương để đọc phần tóm tắt kiến thức.
              </div>
            ) : (
              <div className="space-y-3">
                {lesson.attachments.map((att) => {
                  const docItem: DocumentViewerItem = {
                    id: att.id,
                    title: att.title,
                    mimeType: att.mimeType,
                    fileSize: att.fileSize,
                    allowDownload: att.allowDownload,
                    isBrokenDemo: att.isBrokenDemo,
                    pages: att.pages,
                  };
                  return (
                    <AttachmentRow
                      key={att.id}
                      attachment={att}
                      isDownloaded={state.downloadedAttachmentIds.includes(att.id)}
                      isOffline={isOffline}
                      onOpen={() => setActiveDoc(docItem)}
                      onDownload={() => handleDownloadAttachment(docItem)}
                    />
                  );
                })}
              </div>
            )}
          </div>

          {/* Prev & Next Lesson */}
          {(prevLesson || nextLesson) && (
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 pt-2">
              {prevLesson ? (
                <button
                  type="button"
                  onClick={() => pushRoute({ screen: 'lesson', lessonId: prevLesson.id })}
                  className="bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 rounded-2xl p-4 text-left hover:border-[#4F63E6] transition-colors cursor-pointer"
                >
                  <div className="text-xs text-[#687089] flex items-center gap-1">
                    <ArrowLeft size={13} />
                    <span>Bài trước</span>
                  </div>
                  <div className="font-semibold text-sm text-[#202640] dark:text-[#F3F5FD] mt-1 line-clamp-1">
                    {prevLesson.title}
                  </div>
                </button>
              ) : (
                <div />
              )}
              {nextLesson && (
                <button
                  type="button"
                  onClick={() => pushRoute({ screen: 'lesson', lessonId: nextLesson.id })}
                  className="bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 rounded-2xl p-4 text-right hover:border-[#4F63E6] transition-colors cursor-pointer"
                >
                  <div className="text-xs text-[#687089] flex items-center justify-end gap-1">
                    <span>Bài tiếp theo</span>
                    <ArrowRight size={13} />
                  </div>
                  <div className="font-semibold text-sm text-[#202640] dark:text-[#F3F5FD] mt-1 line-clamp-1">
                    {nextLesson.title}
                  </div>
                </button>
              )}
            </div>
          )}
        </div>
      )}

      {/* Segment 2: Đề cương */}
      {segment === 'outline' && (
        <div>
          {!outline || outline.format === OutlineFormat.None ? (
            <EmptyStateView
              title="Bài học này chưa có đề cương riêng"
              description="Cô giáo chưa cập nhật bản đề cương chi tiết cho bài này. Con hãy xem phần Nội dung hoặc tài liệu đính kèm nhé."
              actionLabel="Xem mục Nội dung"
              onAction={() => setSegment('content')}
            />
          ) : outline.format === OutlineFormat.Structured && outline.structuredContent ? (
            <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 space-y-6">
              <div>
                <div className="text-xs font-medium text-[#22A99A]">
                  Đề cương có cấu trúc (API) · Nội dung minh họa
                </div>
                <h2 className="font-display font-bold text-xl text-[#202640] dark:text-[#F3F5FD] mt-1">
                  {outline.title}
                </h2>
              </div>

              <div className="space-y-6">
                {outline.structuredContent.map((sec, idx) => (
                  <div
                    key={idx}
                    className="space-y-2.5 pb-5 border-b border-[#202640]/6 dark:border-white/8 last:border-b-0 last:pb-0"
                  >
                    <h3 className="font-display font-bold text-base sm:text-lg text-[#202640] dark:text-[#F3F5FD]">
                      {sec.heading}
                    </h3>
                    <ul className="space-y-2 text-sm sm:text-base text-[#202640]/90 dark:text-[#F3F5FD]/90 leading-relaxed list-disc pl-5">
                      {sec.bullets.map((b, bi) => (
                        <li key={bi}>{b}</li>
                      ))}
                    </ul>
                    {sec.example && (
                      <div className="mt-3 p-4 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45] border border-[#4F63E6]/15 text-sm text-[#202640] dark:text-[#F3F5FD]">
                        <span className="font-semibold text-[#4F63E6] dark:text-[#8190F7]">
                          Ví dụ:{' '}
                        </span>
                        {sec.example}
                      </div>
                    )}
                  </div>
                ))}
              </div>
            </div>
          ) : outline.format === OutlineFormat.PDF ? (
            <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
              <div className="flex items-start gap-4">
                <div className="w-12 h-12 rounded-2xl bg-[#4F63E6]/12 text-[#4F63E6] dark:text-[#8190F7] flex items-center justify-center shrink-0">
                  <FileText size={24} />
                </div>
                <div>
                  <h2 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
                    {outline.title}
                  </h2>
                  <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-1">
                    Đề cương định dạng PDF ({outline.fileSize || '510 KB'}). Mở bằng trình đọc PDF để phóng to, chuyển trang hoặc tải đọc offline.
                  </p>
                </div>
              </div>
              <PrimaryButton
                gradeBand={gradeBand}
                onClick={() =>
                  setActiveDoc({
                    id: outline.id,
                    title: outline.title,
                    mimeType: 'application/pdf',
                    fileSize: outline.fileSize || '510 KB',
                    allowDownload: outline.allowDownload !== false,
                    pages: outline.pdfPages,
                  })
                }
              >
                Mở đọc PDF
              </PrimaryButton>
            </div>
          ) : (
            <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
              <div className="flex items-start gap-4">
                <div className="w-12 h-12 rounded-2xl bg-[#FFCB66]/25 text-[#9B6106] dark:text-[#FFCB66] flex items-center justify-center shrink-0">
                  <FileWarning size={24} />
                </div>
                <div>
                  <h2 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
                    {outline.title}
                  </h2>
                  <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-1">
                    Đề cương này ở định dạng Word (.docx), chưa hỗ trợ hiển thị trực tiếp trong trình đọc PDF. Bấm để xem hướng dẫn mở tệp phù hợp.
                  </p>
                </div>
              </div>
              <PrimaryButton
                variant="outline"
                onClick={() =>
                  setActiveDoc({
                    id: outline.id,
                    title: outline.title,
                    mimeType:
                      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
                    fileSize: outline.fileSize || '84 KB',
                    allowDownload: true,
                  })
                }
              >
                Xem thông tin tệp
              </PrimaryButton>
            </div>
          )}
        </div>
      )}

      {/* Segment 3: Luyện tập */}
      {segment === 'exercise' && (
        <div>
          {exercises.length === 0 ? (
            <EmptyStateView
              title="Bài học này chưa có bài luyện tập"
              description="Cô giáo chưa thêm câu hỏi cho bài giảng này. Con có thể đọc kỹ lại phần Nội dung và đánh dấu đã học khi hoàn tất."
              actionLabel="Quay lại Nội dung"
              onAction={() => setSegment('content')}
            />
          ) : (
            <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 sm:p-8 flex flex-col sm:flex-row sm:items-center justify-between gap-6">
              <div className="space-y-2 max-w-xl">
                <div className="w-12 h-12 rounded-2xl bg-[#22A99A]/15 text-[#22A99A] flex items-center justify-center mb-2">
                  <BookOpenCheck size={24} />
                </div>
                <h2 className="font-display font-bold text-xl text-[#202640] dark:text-[#F3F5FD]">
                  Bài luyện tập ({exercises.length} câu hỏi)
                </h2>
                <p className="text-sm sm:text-base text-[#687089] dark:text-[#A5AEC8] leading-relaxed">
                  Làm từng câu một, không giới hạn thời gian. Nếu trả lời sai 2 lần liên tiếp, cô sẽ hiện gợi ý giúp con tự tìm ra đáp án.
                </p>
                {progress?.bestExerciseScore !== undefined && (
                  <p className="text-sm font-semibold text-[#177A6F] dark:text-[#4AD6C6] tabular-nums">
                    Kết quả tốt nhất trước đó: {progress.bestExerciseScore}/{progress.totalExercises} câu đúng
                  </p>
                )}
                <p className="text-xs text-[#687089] dark:text-[#A5AEC8]">
                  Lưu ý: Bộ câu hỏi minh họa dùng cho bản demo, không phải ngân hàng đề thẩm định chính thức.
                </p>
              </div>
              <PrimaryButton
                variant="secondary"
                gradeBand={gradeBand}
                onClick={() => pushRoute({ screen: 'exercise', lessonId: lesson.id })}
              >
                <span>Bắt đầu luyện tập</span>
                <ArrowRight size={18} />
              </PrimaryButton>
            </div>
          )}
        </div>
      )}

      {/* Document Reader Modal */}
      {activeDoc && (
        <DocumentReaderModal
          doc={activeDoc}
          isDownloaded={state.downloadedAttachmentIds.includes(activeDoc.id)}
          isOffline={isOffline}
          onDownload={() => handleDownloadAttachment(activeDoc)}
          onClose={() => setActiveDoc(null)}
        />
      )}
    </div>
  );
}
