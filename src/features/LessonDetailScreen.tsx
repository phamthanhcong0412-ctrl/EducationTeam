import React, { useEffect, useState } from 'react';
import {
  Bookmark,
  Check,
  ChevronLeft,
  ChevronRight,
  Paperclip,
  Play,
} from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import {
  LESSONS,
  OUTLINES,
  SUBJECTS,
  TEACHERS,
  isLessonAccessible,
} from '../data/mockCatalog';
import { OutlineFormat } from '../models/types';
import { DocumentReaderModal, DocumentViewerItem } from './DocumentReaderModal';
import { LessonHeroDiagram, getInitials } from '../components/StitchIllustrations';

type LessonTab = 'content' | 'outline' | 'practice';

/**
 * Màn 3: Chi tiết bài học (tham chiếu trực tiếp Stitch ChiTietBaiHoc.html).
 * - Thanh trên cùng cố định: Quay lại, bộ đếm Bài XX / YY, Lưu bài.
 * - Khung video 16:9 nền hồng nhạt #FCECEE kèm minh họa nét mực (chỉ nhúng iframe YouTube khi có videoId thật).
 * - 3 mục: Nội dung | Đề cương | Luyện tập.
 * - Nút "Đánh dấu đã học" tách riêng khỏi thao tác mở bài + chuyển Bài trước / Bài tiếp theo.
 */
export function LessonDetailScreen({ lessonId }: { lessonId: string }) {
  const {
    state,
    popRoute,
    pushRoute,
    toggleSaveLesson,
    toggleLessonCompleted,
    recordVideoProgress,
    markAttachmentDownloaded,
  } = useAppState();

  const [activeTab, setActiveTab] = useState<LessonTab>('content');
  const [activeDoc, setActiveDoc] = useState<DocumentViewerItem | null>(null);
  const [embedStarted, setEmbedStarted] = useState(false);
  const [selectedAnswers, setSelectedAnswers] = useState<Record<string, number>>({});

  // Đặt lại trạng thái tạm khi chuyển sang bài khác
  useEffect(() => {
    setActiveTab('content');
    setEmbedStarted(false);
    setSelectedAnswers({});
  }, [lessonId]);

  const lesson = LESSONS.find((l) => l.id === lessonId);
  if (!lesson || !isLessonAccessible(lesson)) {
    return (
      <div className="p-6 text-center space-y-4">
        <p className="font-display font-bold text-[18px]">Bài giảng không khả dụng</p>
        <button
          type="button"
          onClick={popRoute}
          className="rounded-full bg-[#27293F] text-white px-5 py-2.5 text-[14px] font-semibold cursor-pointer"
        >
          Quay lại
        </button>
      </div>
    );
  }

  const teacher = TEACHERS.find((t) => t.id === lesson.teacherId);
  const subject = SUBJECTS.find((s) => s.id === lesson.subjectId);
  const outline = lesson.outlineId ? OUTLINES[lesson.outlineId] : undefined;
  const isSaved = state.savedLessonIds.includes(lesson.id);
  const isDone = Boolean(state.progressMap[lesson.id]?.isCompleted);

  const siblings = LESSONS.filter(
    (l) => l.courseId === lesson.courseId && isLessonAccessible(l)
  ).sort((a, b) => a.order - b.order);
  const currentIdx = siblings.findIndex((l) => l.id === lesson.id);
  const prevLesson = currentIdx > 0 ? siblings[currentIdx - 1] : null;
  const nextLesson = currentIdx < siblings.length - 1 ? siblings[currentIdx + 1] : null;
  const counterLabel = `Bài ${String(currentIdx + 1).padStart(2, '0')} / ${String(
    Math.max(1, siblings.length)
  ).padStart(2, '0')}`;

  return (
    <div className="flex flex-col min-h-screen">
      {/* Thanh điều hướng trên cùng */}
      <header className="px-5 pt-4 pb-3 flex items-center justify-between gap-3 border-b border-[#E6E6EB] dark:border-white/10 bg-white dark:bg-[#141625] sticky top-0 z-20">
        <button
          type="button"
          onClick={popRoute}
          aria-label="Quay lại"
          className="inline-flex items-center justify-center w-9 h-9 rounded-full bg-[#F2F2F4] dark:bg-[#23263B] text-[#27293F] dark:text-[#F4F4F8] cursor-pointer"
        >
          <ChevronLeft size={20} />
        </button>

        <span className="font-display font-semibold text-[13px] text-[#5A5D72] dark:text-[#A7ABBE] tabular-nums">
          {counterLabel}
        </span>

        <button
          type="button"
          onClick={() => toggleSaveLesson(lesson.id)}
          aria-pressed={isSaved}
          aria-label={isSaved ? 'Bỏ lưu bài' : 'Lưu bài'}
          className={`inline-flex items-center justify-center w-9 h-9 rounded-full cursor-pointer ${
            isSaved
              ? 'bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8]'
              : 'bg-[#F2F2F4] dark:bg-[#23263B] text-[#5A5D72]'
          }`}
        >
          <Bookmark size={16} className={isSaved ? 'fill-current' : ''} />
        </button>
      </header>

      <div className="px-5 py-5 flex flex-col gap-6 flex-1">
        {/* Khung video tỉ lệ 16:9 */}
        {lesson.youtubeStatus !== 'none' && (
          <section aria-label="Video bài giảng">
            <div className="relative w-full aspect-video rounded-[18px] bg-[#FCECEE] dark:bg-[#34252C] overflow-hidden flex flex-col items-center justify-center gap-3 p-4">
              {embedStarted && lesson.youtubeStatus === 'embeddable' && lesson.youtubeVideoId ? (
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
                        setEmbedStarted(true);
                        recordVideoProgress(lesson.id, 0.25);
                      }}
                      className="inline-flex items-center gap-2 rounded-[12px] bg-[#27293F] text-white px-4 py-2 font-display font-semibold text-[13px] cursor-pointer"
                    >
                      <Play size={14} className="fill-current" />
                      <span>Xem bài giảng ({lesson.durationLabel})</span>
                    </button>
                  ) : (
                    <div className="text-center space-y-1">
                      <span className="inline-flex items-center gap-2 rounded-[12px] bg-[#27293F] text-white px-4 py-2 font-display font-semibold text-[13px]">
                        <Play size={14} className="fill-current" />
                        <span>Xem bài giảng ({lesson.durationLabel})</span>
                      </span>
                      {lesson.youtubeNote && (
                        <p className="text-[11px] text-[#5A5D72] dark:text-[#A7ABBE]">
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

        {/* Tên bài & thông tin giáo viên */}
        <section className="flex flex-col gap-3">
          <h1 className="font-display font-bold text-[24px] leading-[1.25] text-[#27293F] dark:text-[#F4F4F8]">
            {lesson.title}
          </h1>

          {teacher && (
            <div className="flex items-center gap-2.5">
              <div className="inline-flex items-center justify-center w-8 h-8 rounded-full bg-[#F5B7B8] text-[#27293F] font-display font-bold text-[12px] shrink-0">
                {getInitials(teacher.name)}
              </div>
              <span className="text-[14px] text-[#5A5D72] dark:text-[#A7ABBE]">
                {teacher.name} · {subject?.name} lớp {lesson.gradeId}
              </span>
            </div>
          )}
        </section>

        {/* Thanh chuyển 3 mục: Nội dung | Đề cương | Luyện tập */}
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
                { key: 'practice', label: 'Luyện tập' },
              ] as const
            ).map((tab) => {
              const active = activeTab === tab.key;
              return (
                <button
                  key={tab.key}
                  type="button"
                  role="tab"
                  aria-selected={active}
                  onClick={() => setActiveTab(tab.key)}
                  className={`py-2 px-2 rounded-[8px] font-display font-semibold text-[13px] min-h-[38px] transition-colors cursor-pointer ${
                    active
                      ? 'bg-white dark:bg-[#141625] text-[#27293F] dark:text-[#F4F4F8]'
                      : 'text-[#5A5D72] dark:text-[#A7ABBE]'
                  }`}
                >
                  {tab.label}
                </button>
              );
            })}
          </div>

          {/* Tab 1: Nội dung (trình bày như trang đọc, không bọc card quanh từng đoạn) */}
          {activeTab === 'content' && (
            <div className="flex flex-col gap-5">
              <article className="flex flex-col gap-4 max-w-prose">
                <h2 className="font-display font-bold text-[20px] leading-snug text-[#27293F] dark:text-[#F4F4F8]">
                  1. Kiến thức chính
                </h2>
                <p className="text-[16px] leading-[1.6] text-[#27293F] dark:text-[#F4F4F8]">
                  {lesson.summary}
                </p>
                {lesson.detailParagraph && (
                  <p className="text-[16px] leading-[1.6] text-[#27293F] dark:text-[#F4F4F8]">
                    {lesson.detailParagraph}
                  </p>
                )}
                {lesson.keyTakeaway && (
                  <div className="border-l-2 border-[#27293F] dark:border-[#F5B7B8] pl-4 py-1">
                    <p className="text-[14px] leading-relaxed text-[#27293F] dark:text-[#F4F4F8]">
                      <strong>Ghi nhớ:</strong> {lesson.keyTakeaway}
                    </p>
                  </div>
                )}
              </article>

              {/* Tệp đính kèm dạng hàng */}
              <div className="flex flex-col gap-2 pt-2">
                <h3 className="font-display font-bold text-[17px] text-[#27293F] dark:text-[#F4F4F8]">
                  Tệp đính kèm
                </h3>

                {lesson.attachments.length === 0 ? (
                  <p className="text-[14px] text-[#5A5D72] py-2 border-t border-[#E6E6EB] dark:border-white/10">
                    Bài học này chưa có tệp đính kèm thêm.
                  </p>
                ) : (
                  <ul className="divide-y divide-[#E6E6EB] dark:divide-white/10 border-t border-b border-[#E6E6EB] dark:border-white/10">
                    {lesson.attachments.map((att) => (
                      <li key={att.id} className="flex items-center justify-between gap-3 py-3">
                        <div className="flex items-center gap-3 min-w-0">
                          <div className="w-9 h-9 rounded-[8px] bg-[#F2F2F4] dark:bg-[#23263B] text-[#27293F] dark:text-[#F5B7B8] inline-flex items-center justify-center shrink-0">
                            <Paperclip size={16} />
                          </div>
                          <div className="flex flex-col min-w-0">
                            <span className="text-[14px] text-[#27293F] dark:text-[#F4F4F8] truncate">
                              {att.title}
                            </span>
                            <span className="text-[12px] font-semibold text-[#5A5D72]">
                              PDF · {att.fileSize}
                            </span>
                          </div>
                        </div>

                        <button
                          type="button"
                          onClick={() =>
                            setActiveDoc({
                              id: att.id,
                              title: att.title,
                              mimeType: att.mimeType,
                              fileSize: att.fileSize,
                              allowDownload: att.allowDownload,
                              pages: att.pages,
                            })
                          }
                          className="rounded-full bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8] px-4 py-1.5 font-display font-semibold text-[13px] cursor-pointer shrink-0"
                        >
                          Mở
                        </button>
                      </li>
                    ))}
                  </ul>
                )}
              </div>
            </div>
          )}

          {/* Tab 2: Đề cương */}
          {activeTab === 'outline' && (
            <div>
              {!outline || outline.format === OutlineFormat.None ? (
                <p className="text-[14px] text-[#5A5D72] py-4">
                  Cô giáo chưa cập nhật đề cương cho bài học này.
                </p>
              ) : outline.format === OutlineFormat.Structured && outline.sections ? (
                <ol className="divide-y divide-[#E6E6EB] dark:divide-white/10">
                  {outline.sections.map((sec, idx) => (
                    <li key={idx} className="py-3 flex items-baseline gap-3">
                      <span className="font-display font-semibold text-[13px] text-[#27293F] dark:text-[#F5B7B8] tabular-nums shrink-0">
                        {String(idx + 1).padStart(2, '0')}
                      </span>
                      <div className="space-y-1">
                        <p className="text-[16px] text-[#27293F] dark:text-[#F4F4F8] font-medium">
                          {sec.heading}
                        </p>
                        {sec.bullets.map((b, bi) => (
                          <p key={bi} className="text-[14px] text-[#5A5D72] dark:text-[#A7ABBE]">
                            • {b}
                          </p>
                        ))}
                        {sec.example && (
                          <p className="text-[13px] text-[#27293F] dark:text-[#F4F4F8] bg-[#F2F2F4] dark:bg-[#23263B] rounded-[8px] px-3 py-1.5">
                            Ví dụ: {sec.example}
                          </p>
                        )}
                      </div>
                    </li>
                  ))}
                </ol>
              ) : (
                <div className="py-3 flex items-center justify-between gap-3 border-t border-b border-[#E6E6EB] dark:border-white/10">
                  <div>
                    <p className="font-display font-bold text-[15px]">{outline.title}</p>
                    <p className="text-[12px] text-[#5A5D72]">PDF · {outline.fileSize}</p>
                  </div>
                  <button
                    type="button"
                    onClick={() =>
                      setActiveDoc({
                        id: outline.id,
                        title: outline.title,
                        mimeType: 'application/pdf',
                        fileSize: outline.fileSize || 'PDF',
                        allowDownload: outline.allowDownload !== false,
                        pages: outline.pdfPages,
                      })
                    }
                    className="rounded-full bg-[#FCECEE] text-[#27293F] px-4 py-1.5 font-display font-semibold text-[13px] cursor-pointer"
                  >
                    Mở PDF
                  </button>
                </div>
              )}
            </div>
          )}

          {/* Tab 3: Luyện tập (trắc nghiệm 2x2 ngay trong tab) */}
          {activeTab === 'practice' && (
            <div className="flex flex-col gap-5">
              {lesson.exercises.length === 0 ? (
                <p className="text-[14px] text-[#5A5D72] py-4">
                  Bài học này chưa có câu hỏi luyện tập. Con cứ đọc kỹ tóm tắt rồi đánh dấu đã học nhé.
                </p>
              ) : (
                lesson.exercises.map((ex, idx) => {
                  const chosen = selectedAnswers[ex.id];
                  const isCorrect = chosen === ex.correctIndex;
                  return (
                    <div key={ex.id} className="flex flex-col gap-3">
                      <p className="text-[16px] text-[#27293F] dark:text-[#F4F4F8]">
                        <strong>Câu {idx + 1}:</strong> {ex.question}
                      </p>

                      <div className="grid grid-cols-2 gap-2.5">
                        {ex.options.map((opt, optIdx) => {
                          const picked = chosen === optIdx;
                          const rightOpt = optIdx === ex.correctIndex;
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
                                  : 'bg-[#F2F2F4] dark:bg-[#23263B] border-[#E6E6EB] dark:border-white/10 text-[#27293F] dark:text-[#F4F4F8]'
                              }`}
                            >
                              {opt}
                            </button>
                          );
                        })}
                      </div>

                      {chosen !== undefined && (
                        <p
                          className={`text-[14px] ${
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
                })
              )}
            </div>
          )}
        </section>

        {/* CTA Đánh dấu đã học + điều hướng Bài trước / Bài tiếp theo */}
        <section className="pt-4 flex flex-col gap-4 border-t border-[#E6E6EB] dark:border-white/10 mt-auto">
          <button
            type="button"
            onClick={() => toggleLessonCompleted(lesson.id)}
            className={`w-full inline-flex items-center justify-center gap-2 rounded-[12px] px-6 py-3.5 font-display font-bold text-[15px] min-h-[50px] transition-colors cursor-pointer active:scale-[0.98] ${
              isDone
                ? 'bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8]'
                : 'bg-[#27293F] dark:bg-[#F5B7B8] text-white dark:text-[#27293F]'
            }`}
          >
            <Check size={19} strokeWidth={2.5} />
            <span>{isDone ? 'Đã học bài này' : 'Đánh dấu đã học'}</span>
          </button>

          <div className="flex items-center justify-between gap-3">
            {prevLesson ? (
              <button
                type="button"
                onClick={() => pushRoute({ screen: 'lesson', lessonId: prevLesson.id })}
                className="inline-flex items-center gap-1.5 py-2 px-3 rounded-full bg-[#F2F2F4] dark:bg-[#23263B] text-[#27293F] dark:text-[#F4F4F8] font-display font-semibold text-[13px] cursor-pointer"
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
                className="inline-flex items-center gap-1.5 py-2 px-3 rounded-full bg-[#F2F2F4] dark:bg-[#23263B] text-[#27293F] dark:text-[#F4F4F8] font-display font-semibold text-[13px] cursor-pointer"
              >
                <span>Bài tiếp theo</span>
                <ChevronRight size={16} />
              </button>
            )}
          </div>
        </section>
      </div>

      {/* Modal xem trước tệp PDF */}
      {activeDoc && (
        <DocumentReaderModal
          doc={activeDoc}
          isDownloaded={state.downloadedAttachmentIds.includes(activeDoc.id)}
          onDownload={() => markAttachmentDownloaded(activeDoc.id)}
          onClose={() => setActiveDoc(null)}
        />
      )}
    </div>
  );
}
