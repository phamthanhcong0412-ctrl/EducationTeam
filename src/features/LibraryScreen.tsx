import React, { useState } from 'react';
import { AlertTriangle, FileText, Trash2 } from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { GRADES, LESSONS, OUTLINES, SUBJECTS } from '../data/mockCatalog';
import { getLessonStatus, isLessonAccessibleToStudent } from '../data/domainLogic';
import { NetworkSimulationMode, PublicationStatus, getGradeBand } from '../models/types';
import { EmptyStateView, LessonCard } from '../components/DesignSystem';
import { DocumentReaderModal, DocumentViewerItem } from './DocumentReaderModal';

type LibraryTab = 'saved' | 'in_progress' | 'completed' | 'downloaded';

export function LibraryScreen() {
  const {
    state,
    pushRoute,
    openExploreWithFilter,
    toggleSaveLesson,
    toggleDownloadedAttachment,
  } = useAppState();

  const [tab, setTab] = useState<LibraryTab>('saved');
  const [gradeFilter, setGradeFilter] = useState<number | null>(null);
  const [subjectFilter, setSubjectFilter] = useState<string | null>(null);
  const [activeDoc, setActiveDoc] = useState<DocumentViewerItem | null>(null);

  const gradeBand = getGradeBand(state.profile.gradeId);
  const isOffline = state.settings.networkMode === NetworkSimulationMode.Offline;

  const matchesFilters = (gradeId: number, subjectId: string) => {
    if (gradeFilter !== null && gradeId !== gradeFilter) return false;
    if (subjectFilter !== null && subjectId !== subjectFilter) return false;
    return true;
  };

  // Saved lessons (split into accessible vs removed/archived so removed items show a clear notice)
  const savedItems = state.savedLessonIds
    .map((id) => LESSONS.find((l) => l.id === id))
    .filter((l): l is NonNullable<typeof l> => Boolean(l));

  const savedRemovedLessons = savedItems.filter(
    (l) =>
      l.publicationStatus === PublicationStatus.Archived ||
      !isLessonAccessibleToStudent(l, state.joinedGroupIds)
  );
  const savedActiveLessons = savedItems.filter(
    (l) =>
      isLessonAccessibleToStudent(l, state.joinedGroupIds) &&
      matchesFilters(l.gradeId, l.subjectId)
  );

  // In-progress lessons
  const inProgressLessons = LESSONS.filter(
    (l) =>
      isLessonAccessibleToStudent(l, state.joinedGroupIds) &&
      getLessonStatus(state.progressMap[l.id]) === 'in_progress' &&
      matchesFilters(l.gradeId, l.subjectId)
  );

  // Completed lessons
  const completedLessons = LESSONS.filter(
    (l) =>
      isLessonAccessibleToStudent(l, state.joinedGroupIds) &&
      getLessonStatus(state.progressMap[l.id]) === 'completed' &&
      matchesFilters(l.gradeId, l.subjectId)
  );

  // Downloaded documents (from attachments or PDF outlines)
  const downloadedDocs: Array<{
    doc: DocumentViewerItem;
    lessonTitle: string;
    gradeId: number;
    subjectId: string;
  }> = [];

  for (const lesson of LESSONS) {
    for (const att of lesson.attachments) {
      if (
        state.downloadedAttachmentIds.includes(att.id) &&
        matchesFilters(lesson.gradeId, lesson.subjectId)
      ) {
        downloadedDocs.push({
          doc: {
            id: att.id,
            title: att.title,
            mimeType: att.mimeType,
            fileSize: att.fileSize,
            allowDownload: att.allowDownload,
            pages: att.pages,
          },
          lessonTitle: lesson.title,
          gradeId: lesson.gradeId,
          subjectId: lesson.subjectId,
        });
      }
    }
    if (lesson.outlineId && state.downloadedAttachmentIds.includes(lesson.outlineId)) {
      const outline = OUTLINES[lesson.outlineId];
      if (outline && matchesFilters(lesson.gradeId, lesson.subjectId)) {
        downloadedDocs.push({
          doc: {
            id: outline.id,
            title: outline.title,
            mimeType: 'application/pdf',
            fileSize: outline.fileSize || '500 KB',
            allowDownload: true,
            pages: outline.pdfPages,
          },
          lessonTitle: lesson.title,
          gradeId: lesson.gradeId,
          subjectId: lesson.subjectId,
        });
      }
    }
  }

  return (
    <div className="space-y-6 pb-6">
      <div className="space-y-1">
        <h1 className="font-display font-bold text-2xl sm:text-3xl text-[#202640] dark:text-[#F3F5FD]">
          Thư viện của con
        </h1>
        <p className="text-sm text-[#687089] dark:text-[#A5AEC8]">
          Bài đã lưu, tiến độ học và tài liệu tải về được giữ nguyên ngay cả khi con đổi khối lớp.
        </p>
      </div>

      {/* 4 Library Segments */}
      <div
        role="tablist"
        aria-label="Danh mục thư viện"
        className="grid grid-cols-2 sm:grid-cols-4 gap-2 p-1.5 rounded-2xl bg-[#EFF2FA] dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10"
      >
        {(
          [
            { key: 'saved', label: `Đã lưu (${state.savedLessonIds.length})` },
            { key: 'in_progress', label: `Đang học (${inProgressLessons.length})` },
            { key: 'completed', label: `Đã hoàn thành (${completedLessons.length})` },
            { key: 'downloaded', label: `Đã tải (${state.downloadedAttachmentIds.length})` },
          ] as const
        ).map((item) => (
          <button
            key={item.key}
            type="button"
            role="tab"
            aria-selected={tab === item.key}
            onClick={() => setTab(item.key)}
            className={`min-h-[44px] px-3 rounded-xl text-xs sm:text-sm font-semibold transition-all cursor-pointer whitespace-nowrap tabular-nums ${
              tab === item.key
                ? 'bg-white dark:bg-[#2A3252] text-[#202640] dark:text-[#F3F5FD] shadow-sm'
                : 'text-[#687089] dark:text-[#A5AEC8] hover:text-[#202640] dark:hover:text-white'
            }`}
          >
            {item.label}
          </button>
        ))}
      </div>

      {/* Filter by Grade & Subject */}
      <div className="flex flex-wrap items-center gap-2.5">
        <select
          aria-label="Lọc thư viện theo khối lớp"
          value={gradeFilter ?? ''}
          onChange={(e) => setGradeFilter(e.target.value ? Number(e.target.value) : null)}
          className="min-h-[44px] px-3.5 rounded-2xl bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 text-sm font-medium text-[#202640] dark:text-[#F3F5FD] cursor-pointer"
        >
          <option value="">Tất cả khối lớp</option>
          {GRADES.map((g) => (
            <option key={g.id} value={g.id}>
              {g.label}
            </option>
          ))}
        </select>

        <select
          aria-label="Lọc thư viện theo môn học"
          value={subjectFilter ?? ''}
          onChange={(e) => setSubjectFilter(e.target.value || null)}
          className="min-h-[44px] px-3.5 rounded-2xl bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 text-sm font-medium text-[#202640] dark:text-[#F3F5FD] cursor-pointer"
        >
          <option value="">Tất cả môn học</option>
          {SUBJECTS.map((s) => (
            <option key={s.id} value={s.id}>
              {s.name}
            </option>
          ))}
        </select>

        {(gradeFilter !== null || subjectFilter !== null) && (
          <button
            type="button"
            onClick={() => {
              setGradeFilter(null);
              setSubjectFilter(null);
            }}
            className="min-h-[44px] px-3 text-sm font-semibold text-[#4F63E6] dark:text-[#8190F7] cursor-pointer"
          >
            Xóa lọc
          </button>
        )}
      </div>

      {/* Tab Content */}
      {tab === 'saved' && (
        <div className="space-y-4">
          {savedRemovedLessons.map((removed) => (
            <div
              key={removed.id}
              className="bg-[#FFF9EA] dark:bg-[#2A251A] border border-[#FFCB66]/45 rounded-2xl p-4 flex flex-col sm:flex-row sm:items-center justify-between gap-3"
            >
              <div className="flex items-start gap-3">
                <AlertTriangle size={20} className="text-[#B8740B] dark:text-[#FFCB66] shrink-0 mt-0.5" />
                <div>
                  <div className="font-semibold text-sm text-[#202640] dark:text-[#FFE3A6]">
                    {removed.title}
                  </div>
                  <p className="text-xs text-[#687089] dark:text-[#D1C9B8] mt-0.5">
                    Bài giảng này đã được giáo viên gỡ khỏi danh sách xuất bản nên tạm thời không thể mở xem.
                  </p>
                </div>
              </div>
              <button
                type="button"
                onClick={() => toggleSaveLesson(removed.id)}
                className="min-h-[42px] px-3.5 rounded-xl bg-white dark:bg-[#1A2035] border border-[#202640]/10 text-xs font-semibold text-[#202640] dark:text-[#F3F5FD] inline-flex items-center gap-1.5 self-start sm:self-auto cursor-pointer"
              >
                <Trash2 size={14} />
                <span>Xóa khỏi danh sách lưu</span>
              </button>
            </div>
          ))}

          {savedActiveLessons.length === 0 && savedRemovedLessons.length === 0 ? (
            <EmptyStateView
              title="Chưa có bài giảng nào được lưu"
              description="Khi thấy bài giảng hay hoặc cần ôn trước khi kiểm tra, hãy bấm biểu tượng Lưu để xem lại nhanh ở đây."
              actionLabel="Khám phá bài giảng"
              onAction={() => openExploreWithFilter({ segment: 'lessons' })}
            />
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
              {savedActiveLessons.map((lesson) => (
                <LessonCard
                  key={lesson.id}
                  lesson={lesson}
                  progress={state.progressMap[lesson.id]}
                  isSaved={true}
                  gradeBand={gradeBand}
                  onOpen={() => pushRoute({ screen: 'lesson', lessonId: lesson.id })}
                  onToggleSave={() => toggleSaveLesson(lesson.id)}
                />
              ))}
            </div>
          )}
        </div>
      )}

      {tab === 'in_progress' &&
        (inProgressLessons.length === 0 ? (
          <EmptyStateView
            title="Chưa có bài nào đang học dở"
            description="Khi con xem video hoặc làm bài luyện tập nhưng chưa đánh dấu hoàn thành, bài học sẽ hiện ở đây để con học tiếp dễ dàng."
            actionLabel="Tìm bài để học"
            onAction={() => openExploreWithFilter({ gradeId: state.profile.gradeId, segment: 'lessons' })}
          />
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
            {inProgressLessons.map((lesson) => (
              <LessonCard
                key={lesson.id}
                lesson={lesson}
                progress={state.progressMap[lesson.id]}
                isSaved={state.savedLessonIds.includes(lesson.id)}
                gradeBand={gradeBand}
                onOpen={() => pushRoute({ screen: 'lesson', lessonId: lesson.id })}
                onToggleSave={() => toggleSaveLesson(lesson.id)}
              />
            ))}
          </div>
        ))}

      {tab === 'completed' &&
        (completedLessons.length === 0 ? (
          <EmptyStateView
            title="Chưa có bài giảng nào hoàn thành"
            description="Sau khi xem xong bài giảng và nắm chắc kiến thức, con hãy bấm nút “Đánh dấu đã học” trong màn hình bài học nhé."
            actionLabel="Xem bài lớp của con"
            onAction={() => openExploreWithFilter({ gradeId: state.profile.gradeId, segment: 'lessons' })}
          />
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
            {completedLessons.map((lesson) => (
              <LessonCard
                key={lesson.id}
                lesson={lesson}
                progress={state.progressMap[lesson.id]}
                isSaved={state.savedLessonIds.includes(lesson.id)}
                gradeBand={gradeBand}
                onOpen={() => pushRoute({ screen: 'lesson', lessonId: lesson.id })}
                onToggleSave={() => toggleSaveLesson(lesson.id)}
              />
            ))}
          </div>
        ))}

      {tab === 'downloaded' &&
        (downloadedDocs.length === 0 ? (
          <EmptyStateView
            title="Chưa có tài liệu nào được tải về"
            description="Mở các đề cương hoặc phiếu bài tập PDF được phép tải xuống để lưu đọc offline ngay cả khi không có mạng. Video YouTube không hỗ trợ tải về."
            actionLabel="Tìm bài có tài liệu PDF"
            onAction={() => openExploreWithFilter({ segment: 'lessons' })}
          />
        ) : (
          <div className="space-y-3">
            {downloadedDocs.map(({ doc, lessonTitle, gradeId }) => (
              <div
                key={doc.id}
                className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-2xl p-4 flex flex-col sm:flex-row sm:items-center justify-between gap-3"
              >
                <button
                  type="button"
                  onClick={() => setActiveDoc(doc)}
                  className="flex items-start sm:items-center gap-3.5 text-left min-w-0 flex-1 cursor-pointer"
                >
                  <div className="w-11 h-11 rounded-2xl bg-[#22A99A]/15 text-[#22A99A] flex items-center justify-center shrink-0">
                    <FileText size={22} />
                  </div>
                  <div className="min-w-0">
                    <div className="font-semibold text-sm text-[#202640] dark:text-[#F3F5FD]">
                      {doc.title}
                    </div>
                    <div className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-0.5">
                      {lessonTitle} · Lớp {gradeId} · {doc.fileSize} · Đọc được khi ngoại tuyến
                    </div>
                  </div>
                </button>
                <div className="flex items-center gap-2 shrink-0">
                  <button
                    type="button"
                    onClick={() => setActiveDoc(doc)}
                    className="min-h-[44px] px-4 rounded-xl bg-[#4F63E6] text-white text-sm font-semibold hover:bg-[#3F52D6] cursor-pointer"
                  >
                    Đọc ngay
                  </button>
                  <button
                    type="button"
                    onClick={() => toggleDownloadedAttachment(doc.id, false)}
                    aria-label="Xóa tài liệu đã tải"
                    className="min-w-[44px] min-h-[44px] rounded-xl bg-[#EFF2FA] dark:bg-[#232A45] text-[#687089] hover:text-rose-600 flex items-center justify-center cursor-pointer"
                  >
                    <Trash2 size={18} />
                  </button>
                </div>
              </div>
            ))}
          </div>
        ))}

      {activeDoc && (
        <DocumentReaderModal
          doc={activeDoc}
          isDownloaded={state.downloadedAttachmentIds.includes(activeDoc.id)}
          isOffline={isOffline}
          onDownload={() => toggleDownloadedAttachment(activeDoc.id, true)}
          onClose={() => setActiveDoc(null)}
        />
      )}
    </div>
  );
}
