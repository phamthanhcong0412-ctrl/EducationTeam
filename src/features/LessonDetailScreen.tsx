import React, { useEffect, useState } from 'react';
import {
  Bookmark,
  Check,
  ChevronLeft,
  ChevronRight,
  Paperclip,
  Play,
  WifiOff,
} from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { COURSES, EXERCISES, LESSONS, OUTLINES, SUBJECTS, TEACHERS } from '../data/mockCatalog';
import { isLessonAccessibleToStudent } from '../data/domainLogic';
import { NetworkSimulationMode, OutlineFormat } from '../models/types';
import { EmptyStateView } from '../components/DesignSystem';
import { DocumentReaderModal, DocumentViewerItem } from './DocumentReaderModal';
import { triggerPdfFileDownload } from '../services/pdfBuilder';
import { LessonHeroDiagram, getInitials } from '../components/StitchIllustrations';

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
  const [embedRequested, setEmbedRequested] = useState(false);
  const [selectedAnswers, setSelectedAnswers] = useState<Record<string, number>>({});

  useEffect(() => {
    setEmbedRequested(false);
    setSelectedAnswers({});
  }, [lessonId]);

  const lesson = LESSONS.find((l) => l.id === lessonId);
  if (!lesson || !isLessonAccessibleToStudent(lesson, state.joinedGroupIds)) {
    return (
      <div className="px-5 py-10">
        <EmptyStateView
          title="Bài giảng không khả dụng"
          description="Bài giảng này có thể đã bị gỡ hoặc yêu cầu tham gia nhóm học của cô."
          actionLabel="Quay lại"
          onAction={popRoute}
        />
      </div>
    );
  }

  const teacher = TEACHERS.find((t) => t.id === lesson.teacherId);
  const subject = SUBJECTS.find((s) => s.id === lesson.subjectId);
  const course = COURSES.find((c) => c.id === lesson.courseId);
  const outline = lesson.outlineId ? OUTLINES[lesson.outlineId] : undefined;
  const exercises = lesson.exerciseSetId ? EXERCISES[lesson.exerciseSetId] || [] : [];

  const isSaved = state.savedLessonIds.includes(lesson.id);
  const progress = state.progressMap[lesson.id];
  const isCompleted = Boolean(progress?.isCompleted);
  const isOffline = state.settings.networkMode === NetworkSimulationMode.Offline;

  const courseLessons = LESSONS.filter(
    (l) => l.courseId === lesson.courseId && isLessonAccessibleToStudent(l, state.joinedGroupIds)
  ).sort((a, b) => a.order - b.order);
  const currentIdx = courseLessons.findIndex((l) => l.id === lesson.id);
  const prevLesson = currentIdx > 0 ? courseLessons[currentIdx - 1] : null;
  const nextLesson =
    currentIdx >= 0 && currentIdx < courseLessons.length - 1
      ? courseLessons[currentIdx + 1]
      : null;

  const counterText = `Bài ${String(currentIdx + 1).padStart(2, '0')} / ${String(
    Math.max(1, courseLessons.length)
  ).padStart(2, '0')}`;

  const handleDownloadAttachment = (doc: DocumentViewerItem) => {
    if (!doc.allowDownload || doc.isBrokenDemo) return;
    toggleDownloadedAttachment(doc.id, true);
    if (doc.mimeType === 'application/pdf') {
      triggerPdfFileDownload(doc.id, doc.title, doc.pages || []);
    }
  };

  return (
    <div className="flex flex-col min-h-[calc(100vh-5rem)]">
      {/* Sticky Top Header Bar matching Stitch ChiTietBaiHoc.html */}
      <header className="px-5 sm:px-0 pt-4 pb-3 flex items-center justify-between gap-3 border-b border-[#E6E6EB] dark:border-white/10 bg-white dark:bg-[#141625] sticky top-0 z-20">
        <button
          type="button"
          onClick={popRoute}
          aria-label="Quay lại Bộ bài giảng"
          className="inline-flex items-center justify-center w-9 h-9 rounded-full bg-[#F2F2F4] dark:bg-[#23263B] text-[#27293F] dark:text-[#F4F4F8] hover:bg-[#E8E8EC] dark:hover:bg-[#2E324C] transition-colors cursor-pointer"
        >
          <ChevronLeft size={20} />
        </button>

        <span className="font-display font-semibold text-[13px] text-[#5A5D72] dark:text-[#A7ABBE] tabular-nums">
          {counterText}
        </span>

        <button
          type="button"
          onClick={() => toggleSaveLesson(lesson.id)}
          aria-pressed={isSaved}
          aria-label={isSaved ? 'Bỏ lưu bài học' : 'Lưu bài học'}
          className={`inline-flex items-center justify-center w-9 h-9 rounded-full transition-colors cursor-pointer ${
            isSaved
              ? 'bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8]'
              : 'bg-[#F2F2F4] dark:bg-[#23263B] text-[#5A5D72] dark:text-[#A7ABBE] hover:text-[#27293F]'
          }`}
        >
          <Bookmark size={16} className={isSaved ? 'fill-current' : ''} />
        </button>
      </header>

      <div className="px-5 sm:px-0 py-5 flex flex-col gap-6 flex-1">
        {/* 16:9 Video Area matching Stitch pastel blush frame + ink diagram */}
        {lesson.youtubeStatus !== 'none' && (
          <section aria-label="Video bài giảng">
            <div className="relative w-full aspect-video rounded-[18px] bg-[#FCECEE] dark:bg-[#34252C] overflow-hidden flex flex-col items-center justify-center gap-3 p-4">
              {isOffline ? (
                <div className="flex flex-col items-center text-center gap-2 max-w-sm">
                  <WifiOff size={28} className="text-[#27293F] dark:text-[#F5B7B8]" />
                  <p className="font-display font-bold text-[15px] text-[#27293F] dark:text-[#F4F4F8]">
                    Cần mạng để xem video YouTube
                  </p>
                  <p className="text-[12px] text-[#5A5D72] dark:text-[#A7ABBE]">
                    Con vẫn đọc được phần Nội dung, Đề cương và PDF đã tải về.
                  </p>
                </div>
              ) : embedRequested && lesson.youtubeStatus === 'embeddable' && lesson.youtubeVideoId ? (
                <iframe
                  className="absolute inset-0 w-full h-full"
                  src={`https://www.youtube-nocookie.com/embed/${lesson.youtubeVideoId}?rel=0&modestbranding=1`}
                  title={lesson.title}
                  allow="accelerometer; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                  allowFullScreen
                />
              ) : (
                <>
                  <LessonHeroDiagram subjectId={lesson.subjectId} />
                  {lesson.youtubeStatus === 'embeddable' && lesson.youtubeVideoId ? (
                    <button
                      type="button"
                      onClick={() => {
                        setEmbedRequested(true);
                        updateVideoProgress(lesson.id, 60, 0.25);
                      }}
                      className="inline-flex items-center gap-2 rounded-[12px] bg-[#27293F] text-white px-4 py-2 font-display font-semibold text-[13px] min-h-[40px] transition-transform active:scale-95 cursor-pointer"
                    >
                      <Play size={14} className="fill-current" />
                      <span>
                        Xem bài giảng{lesson.durationLabel ? ` (${lesson.durationLabel})` : ''}
                      </span>
                    </button>
                  ) : (
                    <div className="text-center space-y-1 max-w-sm">
                      <span className="inline-flex items-center gap-1.5 rounded-[12px] bg-[#27293F] text-white px-4 py-2 font-display font-semibold text-[13px]">
                        <Play size={14} className="fill-current" />
                        <span>
                          {lesson.youtubeStatus === 'unavailable'
                            ? 'Video tạm thời không phát nhúng'
                            : `Chưa gắn mã YouTube${lesson.durationLabel ? ` (${lesson.durationLabel})` : ''}`}
                        </span>
                      </span>
                      {lesson.youtubeNote && (
                        <p className="text-[12px] text-[#5A5D72] dark:text-[#A7ABBE]">
                          {lesson.youtubeNote}
                        </p>
                      )}
                    </div>
                  )}
                </>
              )}
            </div>
          </section>
        )}

        {/* Lesson Title & Teacher Row */}
        <section className="flex flex-col gap-3">
          <h1 className="font-display font-bold text-[24px] leading-[1.25] text-[#27293F] dark:text-[#F4F4F8]">
            {lesson.title}
          </h1>

          <div className="flex items-center gap-2.5 flex-wrap">
            {teacher && (
              <button
                type="button"
                onClick={() => pushRoute({ screen: 'teacher', teacherId: teacher.id })}
                className="inline-flex items-center gap-2.5 cursor-pointer group"
              >
                <span className="inline-flex items-center justify-center w-8 h-8 rounded-full bg-[#F5B7B8] text-[#27293F] font-display font-bold text-[12px] shrink-0">
                  {getInitials(teacher.name)}
                </span>
                <span className="text-[14px] text-[#5A5D72] dark:text-[#A7ABBE] group-hover:text-[#27293F] dark:group-hover:text-white transition-colors">
                  {teacher.name} · {subject?.name} lớp {lesson.gradeId}
                </span>
              </button>
            )}
            {course && (
              <button
                type="button"
                onClick={() => pushRoute({ screen: 'course', courseId: course.id })}
                className="text-[13px] font-semibold text-[#5A5D72] dark:text-[#A7ABBE] underline underline-offset-4 hover:text-[#27293F] cursor-pointer ml-auto"
              >
                Danh sách bài
              </button>
            )}
          </div>
        </section>

        {/* Segmented Control matching Stitch ChiTietBaiHoc.html */}
        <section className="flex flex-col gap-5">
          <div
            role="tablist"
            aria-label="Mục bài học"
            className="grid grid-cols-3 gap-1 p-1 rounded-[12px] bg-[#F2F2F4] dark:bg-[#23263B]"
          >
            {(
              [
                { key: 'content', label: 'Nội dung' },
                { key: 'outline', label: 'Đề cương' },
                { key: 'exercise', label: 'Luyện tập' },
              ] as const
            ).map((tab) => {
              const active = segment === tab.key;
              return (
                <button
                  key={tab.key}
                  type="button"
                  role="tab"
                  aria-selected={active}
                  onClick={() => setSegment(tab.key)}
                  className={`py-2 px-2 rounded-[8px] font-display font-semibold text-[13px] min-h-[40px] transition-colors cursor-pointer ${
                    active
                      ? 'bg-white dark:bg-[#141625] text-[#27293F] dark:text-[#F4F4F8]'
                      : 'text-[#5A5D72] dark:text-[#A7ABBE] hover:text-[#27293F] dark:hover:text-white'
                  }`}
                >
                  {tab.label}
                </button>
              );
            })}
          </div>

          {/* Panel 1: Nội dung — calm reading-page prose (no card around every paragraph) */}
          {segment === 'content' && (
            <div className="flex flex-col gap-5">
              <article className="flex flex-col gap-4 max-w-prose">
                <h2 className="font-display font-bold text-[20px] leading-snug text-[#27293F] dark:text-[#F4F4F8]">
                  1. Tóm tắt kiến thức
                </h2>
                <p className="text-[16px] leading-[1.6] text-[#27293F] dark:text-[#F4F4F8]">
                  {lesson.summary}
                </p>

                {lesson.objectives.length > 0 && (
                  <div className="border-l-2 border-[#27293F] dark:border-[#F5B7B8] pl-4 py-1 space-y-1.5">
                    <p className="text-[14px] font-semibold text-[#27293F] dark:text-[#F4F4F8]">
                      Ghi nhớ & mục tiêu:
                    </p>
                    {lesson.objectives.map((obj, idx) => (
                      <p key={idx} className="text-[14px] leading-relaxed text-[#5A5D72] dark:text-[#A7ABBE]">
                        • {obj}
                      </p>
                    ))}
                  </div>
                )}
              </article>

              {/* Attachments Hairline Rows */}
              <div className="flex flex-col gap-2 pt-2">
                <h3 className="font-display font-bold text-[17px] text-[#27293F] dark:text-[#F4F4F8]">
                  Tệp đính kèm
                </h3>

                {lesson.attachments.length === 0 ? (
                  <p className="text-[14px] text-[#5A5D72] dark:text-[#A7ABBE] py-2 border-t border-[#E6E6EB] dark:border-white/10">
                    Bài học này chưa có tệp đính kèm thêm.
                  </p>
                ) : (
                  <ul className="divide-y divide-[#E6E6EB] dark:divide-white/10 border-t border-b border-[#E6E6EB] dark:border-white/10">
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
                      const isPdf = att.mimeType === 'application/pdf';
                      return (
                        <li key={att.id} className="flex items-center justify-between gap-3 py-3">
                          <div className="flex items-center gap-3 min-w-0">
                            <div className="w-9 h-9 rounded-[8px] bg-[#F2F2F4] dark:bg-[#23263B] text-[#27293F] dark:text-[#F5B7B8] inline-flex items-center justify-center shrink-0">
                              <Paperclip size={16} />
                            </div>
                            <div className="flex flex-col min-w-0">
                              <span className="text-[14px] font-medium text-[#27293F] dark:text-[#F4F4F8] truncate">
                                {att.title}
                              </span>
                              <span className="text-[12px] font-semibold text-[#5A5D72] dark:text-[#A7ABBE]">
                                {isPdf ? 'PDF' : 'DOCX'} · {att.fileSize}
                              </span>
                            </div>
                          </div>

                          <button
                            type="button"
                            onClick={() => setActiveDoc(docItem)}
                            className="rounded-full bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8] px-4 py-1.5 font-display font-semibold text-[13px] min-h-[36px] hover:opacity-85 transition-opacity shrink-0 cursor-pointer"
                          >
                            Mở
                          </button>
                        </li>
                      );
                    })}
                  </ul>
                )}
              </div>
            </div>
          )}

          {/* Panel 2: Đề cương — clean numbered hairline list */}
          {segment === 'outline' && (
            <div>
              {!outline || outline.format === OutlineFormat.None ? (
                <EmptyStateView
                  title="Chưa có đề cương riêng"
                  description="Cô giáo chưa cập nhật đề cương cho bài học này. Con hãy xem mục Nội dung nhé."
                  actionLabel="Xem mục Nội dung"
                  onAction={() => setSegment('content')}
                />
              ) : outline.format === OutlineFormat.Structured && outline.structuredContent ? (
                <ol className="divide-y divide-[#E6E6EB] dark:divide-white/10">
                  {outline.structuredContent.map((sec, idx) => (
                    <li key={idx} className="py-3.5 flex items-baseline gap-3">
                      <span className="font-display font-semibold text-[13px] text-[#27293F] dark:text-[#F5B7B8] tabular-nums shrink-0">
                        {String(idx + 1).padStart(2, '0')}
                      </span>
                      <div className="space-y-1.5">
                        <div className="text-[16px] font-semibold text-[#27293F] dark:text-[#F4F4F8]">
                          {sec.heading}
                        </div>
                        {sec.bullets.map((b, bi) => (
                          <p key={bi} className="text-[14px] leading-relaxed text-[#5A5D72] dark:text-[#A7ABBE]">
                            • {b}
                          </p>
                        ))}
                        {sec.example && (
                          <p className="text-[13px] text-[#27293F] dark:text-[#F4F4F8] bg-[#F2F2F4] dark:bg-[#23263B] rounded-[8px] px-3 py-2">
                            Ví dụ: {sec.example}
                          </p>
                        )}
                      </div>
                    </li>
                  ))}
                </ol>
              ) : (
                <div className="py-4 flex items-center justify-between gap-4 border-t border-b border-[#E6E6EB] dark:border-white/10">
                  <div>
                    <div className="font-display font-bold text-[16px] text-[#27293F] dark:text-[#F4F4F8]">
                      {outline.title}
                    </div>
                    <div className="text-[13px] text-[#5A5D72] dark:text-[#A7ABBE]">
                      {outline.format === OutlineFormat.PDF ? 'PDF' : 'Word (.docx)'} ·{' '}
                      {outline.fileSize || '510 KB'}
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={() =>
                      setActiveDoc({
                        id: outline.id,
                        title: outline.title,
                        mimeType:
                          outline.format === OutlineFormat.PDF
                            ? 'application/pdf'
                            : 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
                        fileSize: outline.fileSize || '510 KB',
                        allowDownload: outline.allowDownload !== false,
                        pages: outline.pdfPages,
                      })
                    }
                    className="rounded-full bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8] px-4 py-2 font-display font-semibold text-[13px] shrink-0 cursor-pointer"
                  >
                    Mở đọc
                  </button>
                </div>
              )}
            </div>
          )}

          {/* Panel 3: Luyện tập — crisp inline 2x2 options grid matching Stitch */}
          {segment === 'exercise' && (
            <div className="flex flex-col gap-5">
              {exercises.length === 0 ? (
                <EmptyStateView
                  title="Chưa có bài luyện tập"
                  description="Cô giáo chưa thêm câu hỏi cho bài giảng này. Con có thể xem lại phần Nội dung nhé."
                  actionLabel="Xem mục Nội dung"
                  onAction={() => setSegment('content')}
                />
              ) : (
                <>
                  {exercises.slice(0, 2).map((ex, idx) => {
                    const opts = ex.options || [];
                    const chosen = selectedAnswers[ex.id];
                    const isCorrect = chosen !== undefined && opts[chosen] === ex.correctAnswer;
                    return (
                      <div key={ex.id} className="flex flex-col gap-3">
                        <p className="text-[16px] leading-relaxed text-[#27293F] dark:text-[#F4F4F8]">
                          <strong>Câu {idx + 1}:</strong> {ex.prompt}
                        </p>

                        {opts.length === 0 ? (
                          <button
                            type="button"
                            onClick={() => pushRoute({ screen: 'exercise', lessonId: lesson.id })}
                            className="self-start rounded-full bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8] px-4 py-2 font-display font-semibold text-[13px] cursor-pointer"
                          >
                            Mở bài tập tương tác
                          </button>
                        ) : (
                          <div className="grid grid-cols-2 gap-2.5">
                            {opts.map((opt, optIdx) => {
                            const picked = chosen === optIdx;
                            const rightOpt = opt === ex.correctAnswer;
                            return (
                              <button
                                key={optIdx}
                                type="button"
                                onClick={() =>
                                  setSelectedAnswers((prev) => ({ ...prev, [ex.id]: optIdx }))
                                }
                                className={`py-3 px-4 rounded-[14px] border font-display font-bold text-[15px] min-h-[48px] transition-colors cursor-pointer ${
                                  picked && rightOpt
                                    ? 'bg-[#FCECEE] dark:bg-[#34252C] border-[#27293F] dark:border-[#F5B7B8] text-[#27293F] dark:text-[#F4F4F8]'
                                    : picked && !rightOpt
                                    ? 'bg-[#FEF8D4] dark:bg-[#312E1F] border-[#F5B7B8] text-[#27293F] dark:text-[#F9E368]'
                                    : 'bg-[#F2F2F4] dark:bg-[#23263B] border-[#E6E6EB] dark:border-white/10 text-[#27293F] dark:text-[#F4F4F8] hover:bg-[#E8E8EC]'
                                }`}
                              >
                                {opt}
                              </button>
                            );
                            })}
                          </div>
                        )}

                        {chosen !== undefined && (
                          <p
                            className={`text-[14px] leading-relaxed ${
                              isCorrect
                                ? 'text-[#246B58] dark:text-[#8DE2B8]'
                                : 'text-[#847030] dark:text-[#F9E368]'
                            }`}
                          >
                            {isCorrect ? 'Chính xác! ' : 'Chưa đúng rồi. '}
                            {ex.explanation}
                          </p>
                        )}
                      </div>
                    );
                  })}

                  {exercises.length > 2 && (
                    <button
                      type="button"
                      onClick={() => pushRoute({ screen: 'exercise', lessonId: lesson.id })}
                      className="self-start rounded-full bg-[#F2F2F4] dark:bg-[#23263B] text-[#27293F] dark:text-[#F4F4F8] px-4 py-2 font-display font-semibold text-[13px] cursor-pointer hover:bg-[#E8E8EC]"
                    >
                      Làm đủ {exercises.length} câu hỏi
                    </button>
                  )}
                </>
              )}
            </div>
          )}
        </section>

        {/* Bottom Action Area: Mark Done + Prev / Next Pills */}
        <section className="pt-4 flex flex-col gap-4 border-t border-[#E6E6EB] dark:border-white/10 mt-auto">
          <button
            type="button"
            onClick={() => toggleLessonCompleted(lesson.id)}
            className={`w-full inline-flex items-center justify-center gap-2 rounded-[12px] px-6 py-3.5 font-display font-bold text-[15px] min-h-[50px] transition-colors cursor-pointer active:scale-[0.98] ${
              isCompleted
                ? 'bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8]'
                : 'bg-[#27293F] dark:bg-[#F5B7B8] text-white dark:text-[#27293F]'
            }`}
          >
            <Check size={19} strokeWidth={2.5} />
            <span>{isCompleted ? 'Đã học bài này' : 'Đánh dấu đã học'}</span>
          </button>

          <div className="flex items-center justify-between gap-3">
            {prevLesson ? (
              <button
                type="button"
                onClick={() => pushRoute({ screen: 'lesson', lessonId: prevLesson.id })}
                className="inline-flex items-center gap-1.5 py-2 px-3.5 rounded-full bg-[#F2F2F4] dark:bg-[#23263B] text-[#27293F] dark:text-[#F4F4F8] font-display font-semibold text-[13px] min-h-[40px] hover:bg-[#E8E8EC] dark:hover:bg-[#2E324C] transition-colors cursor-pointer"
              >
                <ChevronLeft size={16} />
                <span>Bài trước</span>
              </button>
            ) : (
              <span />
            )}

            {nextLesson && (
              <button
                type="button"
                onClick={() => pushRoute({ screen: 'lesson', lessonId: nextLesson.id })}
                className="inline-flex items-center gap-1.5 py-2 px-3.5 rounded-full bg-[#F2F2F4] dark:bg-[#23263B] text-[#27293F] dark:text-[#F4F4F8] font-display font-semibold text-[13px] min-h-[40px] hover:bg-[#E8E8EC] dark:hover:bg-[#2E324C] transition-colors cursor-pointer"
              >
                <span>Bài tiếp theo</span>
                <ChevronRight size={16} />
              </button>
            )}
          </div>
        </section>
      </div>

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
