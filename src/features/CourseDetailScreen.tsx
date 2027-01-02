import React, { useState } from 'react';
import { CheckCircle2, ChevronDown, ChevronLeft, Play } from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { CHAPTERS, COURSES, LESSONS, OUTLINES, SUBJECTS, TEACHERS } from '../data/mockCatalog';
import { getLessonStatus, isLessonAccessibleToStudent } from '../data/domainLogic';
import { OutlineFormat } from '../models/types';
import { EmptyStateView } from '../components/DesignSystem';
import { getInitials } from '../components/StitchIllustrations';

export function CourseDetailScreen({ courseId }: { courseId: string }) {
  const { state, popRoute, pushRoute } = useAppState();
  const [expanded, setExpanded] = useState<Record<string, boolean>>({});

  const course = COURSES.find((c) => c.id === courseId);
  if (!course) {
    return (
      <div className="px-5 py-10">
        <EmptyStateView
          title="Không tìm thấy bộ bài giảng"
          description="Bộ bài giảng này không tồn tại hoặc đã bị gỡ."
          actionLabel="Quay lại"
          onAction={popRoute}
        />
      </div>
    );
  }

  const teacher = TEACHERS.find((t) => t.id === course.teacherId);
  const subject = SUBJECTS.find((s) => s.id === course.subjectId);
  const chapters = CHAPTERS.filter((ch) => ch.courseId === course.id).sort((a, b) => a.order - b.order);
  const accessibleLessons = LESSONS.filter(
    (l) => l.courseId === course.id && isLessonAccessibleToStudent(l, state.joinedGroupIds)
  ).sort((a, b) => a.order - b.order);

  const completedCount = accessibleLessons.filter(
    (l) => state.progressMap[l.id]?.isCompleted
  ).length;

  const inProgressLesson = accessibleLessons
    .filter((l) => getLessonStatus(state.progressMap[l.id]) === 'in_progress')
    .sort(
      (a, b) =>
        new Date(state.progressMap[b.id]?.updatedAt || 0).getTime() -
        new Date(state.progressMap[a.id]?.updatedAt || 0).getTime()
    )[0];

  const primaryLesson =
    inProgressLesson ||
    accessibleLessons.find((l) => !state.progressMap[l.id]?.isCompleted) ||
    accessibleLessons[0];

  const primaryIndex = primaryLesson
    ? accessibleLessons.findIndex((l) => l.id === primaryLesson.id) + 1
    : 1;
  const paddedPrimaryNum = String(primaryIndex).padStart(2, '0');

  let runningNumber = 0;

  return (
    <div className="flex flex-col">
      {/* Compact Ink Navy Header Block matching Stitch BoBaiGiang.html */}
      <header className="bg-[#27293F] dark:bg-[#1D2036] text-white px-5 sm:px-6 pt-5 pb-6 flex flex-col gap-5 sm:rounded-[18px]">
        <div className="flex items-center justify-between gap-3">
          <button
            type="button"
            onClick={popRoute}
            aria-label="Quay lại Trang chủ"
            className="inline-flex items-center justify-center w-9 h-9 rounded-full bg-white text-[#27293F] hover:opacity-90 transition-opacity cursor-pointer"
          >
            <ChevronLeft size={20} />
          </button>

          <span className="font-display font-semibold text-[13px] text-[#F5B7B8]">
            Lớp {course.gradeId} · {subject?.name || 'Môn học'}
          </span>
        </div>

        <div className="flex flex-col gap-3">
          <h1 className="font-display font-bold text-[24px] leading-[1.25] text-white">
            {course.title}
          </h1>

          <div className="flex items-center gap-3">
            {teacher && (
              <button
                type="button"
                onClick={() => pushRoute({ screen: 'teacher', teacherId: teacher.id })}
                aria-label={`Xem hồ sơ ${teacher.name}`}
                className="inline-flex items-center justify-center w-9 h-9 rounded-full bg-[#F5B7B8] text-[#27293F] font-display font-bold text-[13px] shrink-0 cursor-pointer"
              >
                {getInitials(teacher.name)}
              </button>
            )}
            <div className="flex flex-col">
              <button
                type="button"
                onClick={() => teacher && pushRoute({ screen: 'teacher', teacherId: teacher.id })}
                className="font-display font-bold text-[15px] text-white text-left hover:underline cursor-pointer"
              >
                {teacher?.name || 'Giáo viên'}
              </button>
              <span className="text-[12px] font-semibold text-[#D4D4DC] tabular-nums">
                {accessibleLessons.length} bài học · Đã học {completedCount}/{accessibleLessons.length} bài
              </span>
            </div>
          </div>
        </div>

        {primaryLesson && (
          <div className="pt-1">
            <button
              type="button"
              onClick={() => pushRoute({ screen: 'lesson', lessonId: primaryLesson.id })}
              className="w-full inline-flex items-center justify-center gap-2 rounded-[12px] bg-[#F5B7B8] text-[#27293F] px-6 py-3 font-display font-bold text-[15px] min-h-[48px] transition-transform active:scale-[0.98] hover:bg-[#F7C6C7] cursor-pointer"
            >
              <Play size={16} className="fill-current" />
              <span>
                {completedCount > 0 || Boolean(inProgressLesson)
                  ? `Học tiếp bài ${paddedPrimaryNum}`
                  : `Bắt đầu bài ${paddedPrimaryNum}`}
              </span>
            </button>
          </div>
        )}
      </header>

      {/* Expandable Chapters List with numbered circular badges */}
      <div className="px-5 sm:px-0 py-6 flex flex-col gap-6">
        {chapters.map((chapter, chIdx) => {
          const chapterLessons = accessibleLessons.filter((l) => l.chapterId === chapter.id);
          if (chapterLessons.length === 0) return null;
          const isOpen = expanded[chapter.id] !== false;

          return (
            <section key={chapter.id} className="flex flex-col gap-2">
              <button
                type="button"
                aria-expanded={isOpen}
                onClick={() => setExpanded((prev) => ({ ...prev, [chapter.id]: !isOpen }))}
                className="w-full flex items-center justify-between py-2 text-left cursor-pointer"
              >
                <div className="flex flex-col">
                  <span className="text-[12px] font-semibold text-[#5A5D72] dark:text-[#A7ABBE]">
                    Chương {chIdx + 1}
                  </span>
                  <h2 className="font-display font-bold text-[20px] leading-snug text-[#27293F] dark:text-[#F4F4F8]">
                    {chapter.title}
                  </h2>
                </div>
                <ChevronDown
                  size={20}
                  className={`text-[#5A5D72] dark:text-[#A7ABBE] transition-transform duration-150 shrink-0 ${
                    isOpen ? 'rotate-180' : ''
                  }`}
                />
              </button>

              {isOpen && (
                <ul className="divide-y divide-[#E6E6EB] dark:divide-white/10">
                  {chapterLessons.map((lesson) => {
                    runningNumber += 1;
                    const displayNum = String(runningNumber).padStart(2, '0');
                    const status = getLessonStatus(state.progressMap[lesson.id]);
                    const outline = lesson.outlineId ? OUTLINES[lesson.outlineId] : undefined;

                    const formats: string[] = [];
                    if (lesson.youtubeStatus !== 'none') formats.push('Video');
                    if (outline && outline.format !== OutlineFormat.None) formats.push('Đọc');
                    if (lesson.exerciseSetId) formats.push('Luyện tập');
                    const metaText =
                      formats.length > 0
                        ? `${formats.join(' & ')}${lesson.durationLabel ? ` · ${lesson.durationLabel}` : ''}`
                        : lesson.durationLabel || 'Bài học';

                    const isActive = status === 'in_progress';
                    const isDone = status === 'completed';

                    return (
                      <li key={lesson.id} className={isActive ? 'py-1' : ''}>
                        <button
                          type="button"
                          onClick={() => pushRoute({ screen: 'lesson', lessonId: lesson.id })}
                          className={`w-full flex items-center justify-between gap-3 py-3.5 text-left transition-colors cursor-pointer ${
                            isActive
                              ? 'px-3 rounded-[14px] bg-[#FCECEE] dark:bg-[#34252C]'
                              : 'px-2 rounded-[14px] hover:bg-[#F2F2F4] dark:hover:bg-[#23263B]'
                          }`}
                        >
                          <div className="flex items-center gap-3 min-w-0">
                            <span
                              className={`w-7 h-7 rounded-full inline-flex items-center justify-center shrink-0 font-display font-semibold text-[13px] tabular-nums ${
                                isActive
                                  ? 'bg-[#27293F] text-white dark:bg-[#F5B7B8] dark:text-[#27293F]'
                                  : isDone
                                  ? 'bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8]'
                                  : 'bg-[#F2F2F4] dark:bg-[#23263B] text-[#5A5D72] dark:text-[#A7ABBE]'
                              }`}
                            >
                              {displayNum}
                            </span>

                            <div className="flex flex-col min-w-0">
                              <span className="font-display font-bold text-[17px] leading-snug text-[#27293F] dark:text-[#F4F4F8] truncate">
                                {lesson.title}
                              </span>
                              <span
                                className={`text-[13px] font-medium ${
                                  isActive
                                    ? 'text-[#27293F] dark:text-[#F5B7B8]'
                                    : 'text-[#5A5D72] dark:text-[#A7ABBE]'
                                }`}
                              >
                                {metaText}
                              </span>
                            </div>
                          </div>

                          {isDone ? (
                            <span className="text-[12px] font-semibold text-[#27293F] dark:text-[#8DE2B8] shrink-0 inline-flex items-center gap-1">
                              <CheckCircle2 size={15} />
                              <span>Đã học</span>
                            </span>
                          ) : isActive ? (
                            <span className="rounded-full bg-[#F5B7B8] text-[#27293F] px-2.5 py-1 font-display font-bold text-[12px] shrink-0">
                              Đang học
                            </span>
                          ) : (
                            <span className="text-[12px] font-semibold text-[#5A5D72] dark:text-[#A7ABBE] shrink-0">
                              Chưa học
                            </span>
                          )}
                        </button>
                      </li>
                    );
                  })}
                </ul>
              )}
            </section>
          );
        })}
      </div>
    </div>
  );
}
