import React, { useState } from 'react';
import { CheckCircle2, ChevronDown, ChevronLeft, Play } from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import {
  CHAPTERS,
  COURSES,
  LESSONS,
  SUBJECTS,
  TEACHERS,
  getLessonStatus,
  isLessonAccessible,
} from '../data/mockCatalog';
import { getInitials } from '../components/StitchIllustrations';

/**
 * Màn 2: Bộ bài giảng (tham chiếu trực tiếp Stitch BoBaiGiang.html).
 * - Header nền mực xanh đậm #27293F gọn gàng, không dùng ảnh bìa lớn.
 * - Nút chính màu hồng phấn #F5B7B8 mở đúng bài đang học dở (hoặc bài đầu tiên chưa học).
 * - Danh sách chương có thể mở/thu gọn, đánh số tròn 01, 02, 03... và trạng thái rõ ràng.
 */
export function CourseDetailScreen({ courseId }: { courseId: string }) {
  const { state, popRoute, pushRoute } = useAppState();
  // Lưu trạng thái mở/đóng của từng chương (mặc định mở sẵn)
  const [expanded, setExpanded] = useState<Record<string, boolean>>({});

  const course = COURSES.find((c) => c.id === courseId);
  if (!course) {
    return (
      <div className="p-6 text-center space-y-4">
        <p className="font-display font-bold text-[18px]">Không tìm thấy bộ bài giảng</p>
        <button
          type="button"
          onClick={popRoute}
          className="rounded-full bg-[#27293F] text-white px-5 py-2.5 text-[14px] font-semibold cursor-pointer"
        >
          Quay lại Trang chủ
        </button>
      </div>
    );
  }

  const teacher = TEACHERS.find((t) => t.id === course.teacherId);
  const subject = SUBJECTS.find((s) => s.id === course.subjectId);
  const chapters = CHAPTERS.filter((ch) => ch.courseId === course.id).sort(
    (a, b) => a.order - b.order
  );
  const accessibleLessons = LESSONS.filter(
    (l) => l.courseId === course.id && isLessonAccessible(l)
  ).sort((a, b) => a.order - b.order);

  const completedCount = accessibleLessons.filter(
    (l) => state.progressMap[l.id]?.isCompleted
  ).length;

  // Ưu tiên bài đang học dở, sau đó đến bài chưa hoàn thành đầu tiên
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

  const primaryNum = primaryLesson
    ? String(accessibleLessons.findIndex((l) => l.id === primaryLesson.id) + 1).padStart(2, '0')
    : '01';

  let runningNum = 0;

  return (
    <div className="flex flex-col">
      {/* Header nền #27293F */}
      <header className="bg-[#27293F] dark:bg-[#1D2036] text-white px-5 pt-5 pb-6 flex flex-col gap-5">
        <div className="flex items-center justify-between">
          <button
            type="button"
            onClick={popRoute}
            aria-label="Quay lại Trang chủ"
            className="inline-flex items-center justify-center w-9 h-9 rounded-full bg-white text-[#27293F] hover:opacity-90 cursor-pointer"
          >
            <ChevronLeft size={20} />
          </button>

          <span className="font-display font-semibold text-[13px] text-[#F5B7B8]">
            Lớp {course.gradeId} · {subject?.name}
          </span>
        </div>

        <div className="flex flex-col gap-3">
          <h1 className="font-display font-bold text-[24px] leading-[1.25] text-white">
            {course.title}
          </h1>

          <div className="flex items-center gap-3">
            {teacher && (
              <div className="inline-flex items-center justify-center w-9 h-9 rounded-full bg-[#F5B7B8] text-[#27293F] font-display font-bold text-[13px] shrink-0">
                {getInitials(teacher.name)}
              </div>
            )}
            <div className="flex flex-col">
              <span className="font-display font-bold text-[15px] text-white">
                {teacher?.name}
              </span>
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
              className="w-full inline-flex items-center justify-center gap-2 rounded-[12px] bg-[#F5B7B8] text-[#27293F] px-6 py-3 font-display font-bold text-[15px] min-h-[48px] active:scale-[0.98] transition-transform cursor-pointer"
            >
              <Play size={16} className="fill-current" />
              <span>
                {completedCount > 0 || inProgressLesson
                  ? `Học tiếp bài ${primaryNum}`
                  : `Bắt đầu bài ${primaryNum}`}
              </span>
            </button>
          </div>
        )}
      </header>

      {/* Danh sách chương có thể mở/thu gọn */}
      <div className="px-5 py-6 flex flex-col gap-6">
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
                  className={`text-[#5A5D72] transition-transform duration-150 ${
                    isOpen ? 'rotate-180' : ''
                  }`}
                />
              </button>

              {isOpen && (
                <ul className="divide-y divide-[#E6E6EB] dark:divide-white/10">
                  {chapterLessons.map((lesson) => {
                    runningNum += 1;
                    const displayNum = String(runningNum).padStart(2, '0');
                    const status = getLessonStatus(state.progressMap[lesson.id]);
                    const isActive = status === 'in_progress';
                    const isDone = status === 'completed';

                    const tags: string[] = [];
                    if (lesson.youtubeStatus !== 'none') tags.push('Video');
                    if (lesson.outlineId) tags.push('Đọc');
                    if (lesson.exercises.length > 0) tags.push('Luyện tập');
                    const meta = `${tags.length > 0 ? tags.join(' & ') : 'Bài học'} · ${
                      lesson.durationLabel
                    }`;

                    return (
                      <li key={lesson.id} className={isActive ? 'py-1' : ''}>
                        <button
                          type="button"
                          onClick={() => pushRoute({ screen: 'lesson', lessonId: lesson.id })}
                          className={`w-full flex items-center justify-between gap-3 py-3.5 text-left rounded-[14px] transition-colors cursor-pointer ${
                            isActive
                              ? 'px-3 bg-[#FCECEE] dark:bg-[#34252C]'
                              : 'px-2 hover:bg-[#F2F2F4] dark:hover:bg-[#23263B]'
                          }`}
                        >
                          <div className="flex items-center gap-3 min-w-0">
                            <span
                              className={`w-7 h-7 rounded-full inline-flex items-center justify-center shrink-0 font-display font-semibold text-[13px] tabular-nums ${
                                isActive
                                  ? 'bg-[#27293F] text-white dark:bg-[#F5B7B8] dark:text-[#27293F]'
                                  : isDone
                                  ? 'bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8]'
                                  : 'bg-[#F2F2F4] dark:bg-[#23263B] text-[#5A5D72]'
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
                                {meta}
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
                            <span className="text-[12px] font-semibold text-[#5A5D72] shrink-0">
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
