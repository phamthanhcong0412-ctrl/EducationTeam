import React, { useState } from 'react';
import {
  ArrowLeft,
  CheckCircle2,
  ChevronDown,
  ChevronRight,
  Circle,
  Lock,
  Play,
  PlayCircle,
} from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { CHAPTERS, COURSES, LESSONS, SUBJECTS, TEACHERS } from '../data/mockCatalog';
import { getLessonStatus, isLessonAccessibleToStudent } from '../data/domainLogic';
import { ContentVisibility, getGradeBand } from '../models/types';
import {
  CoverArtwork,
  EmptyStateView,
  PrimaryButton,
  ProgressIndicator,
} from '../components/DesignSystem';

export function CourseDetailScreen({ courseId }: { courseId: string }) {
  const { state, popRoute, pushRoute } = useAppState();
  const [expanded, setExpanded] = useState<Record<string, boolean>>({});

  const course = COURSES.find((c) => c.id === courseId);
  if (!course) {
    return (
      <EmptyStateView
        title="Không tìm thấy bộ bài giảng"
        description="Bộ bài giảng này không tồn tại hoặc đã bị gỡ."
        actionLabel="Quay lại"
        onAction={popRoute}
      />
    );
  }

  const teacher = TEACHERS.find((t) => t.id === course.teacherId);
  const subject = SUBJECTS.find((s) => s.id === course.subjectId);
  const gradeBand = getGradeBand(state.profile.gradeId);

  const chapters = CHAPTERS.filter((ch) => ch.courseId === course.id).sort((a, b) => a.order - b.order);
  const accessibleLessons = LESSONS.filter(
    (l) => l.courseId === course.id && isLessonAccessibleToStudent(l, state.joinedGroupIds)
  ).sort((a, b) => a.order - b.order);

  const completedCount = accessibleLessons.filter(
    (l) => state.progressMap[l.id]?.isCompleted
  ).length;
  const progressRatio = accessibleLessons.length > 0 ? completedCount / accessibleLessons.length : 0;

  const firstUnfinished =
    accessibleLessons.find((l) => !state.progressMap[l.id]?.isCompleted) || accessibleLessons[0];
  const hasAnyProgress = accessibleLessons.some((l) => {
    const st = getLessonStatus(state.progressMap[l.id]);
    return st === 'in_progress' || st === 'completed';
  });

  return (
    <div className="space-y-6 pb-6">
      <div className="flex items-center gap-3">
        <button
          type="button"
          onClick={popRoute}
          className="min-w-[44px] min-h-[44px] rounded-2xl bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 flex items-center justify-center text-[#202640] dark:text-[#F3F5FD] cursor-pointer"
          aria-label="Quay lại"
        >
          <ArrowLeft size={20} />
        </button>
        <span className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
          Bộ bài giảng
        </span>
      </div>

      {/* Hero Course Header */}
      <section className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl overflow-hidden grid grid-cols-1 lg:grid-cols-5 items-stretch">
        <div className="lg:col-span-2 aspect-[4/3] lg:aspect-auto">
          <CoverArtwork src={course.coverURL} alt={course.title} theme={course.coverTheme} />
        </div>
        <div className="lg:col-span-3 p-6 flex flex-col justify-between gap-4">
          <div>
            <div className="text-xs font-medium text-[#4F63E6] dark:text-[#8190F7] flex items-center gap-1.5">
              <span>{subject?.name}</span>
              <span aria-hidden="true">·</span>
              <span>Lớp {course.gradeId}</span>
            </div>
            <h1 className="font-display font-bold text-2xl text-[#202640] dark:text-[#F3F5FD] mt-1">
              {course.title}
            </h1>
            {teacher && (
              <button
                type="button"
                onClick={() => pushRoute({ screen: 'teacher', teacherId: teacher.id })}
                className="text-sm font-semibold text-[#687089] dark:text-[#A5AEC8] hover:text-[#4F63E6] mt-1 cursor-pointer"
              >
                Giáo viên: {teacher.name}
              </button>
            )}
            <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-3 leading-relaxed">
              {course.description}
            </p>
          </div>

          <div className="space-y-4 pt-3 border-t border-[#202640]/6 dark:border-white/8">
            <ProgressIndicator
              value={progressRatio}
              completed={progressRatio === 1 && accessibleLessons.length > 0}
              label={`Tiến độ bộ bài giảng (${completedCount}/${accessibleLessons.length} bài)`}
            />
            {firstUnfinished && (
              <PrimaryButton
                gradeBand={gradeBand}
                onClick={() => pushRoute({ screen: 'lesson', lessonId: firstUnfinished.id })}
              >
                <Play size={18} />
                <span>{hasAnyProgress ? 'Học tiếp' : 'Bắt đầu học'}</span>
              </PrimaryButton>
            )}
          </div>
        </div>
      </section>

      {/* Expandable Chapters */}
      <section className="space-y-3">
        <h2 className="font-display font-bold text-xl text-[#202640] dark:text-[#F3F5FD]">
          Nội dung các chương
        </h2>
        {chapters.map((chapter) => {
          const chapterLessons = accessibleLessons.filter((l) => l.chapterId === chapter.id);
          const isOpen = expanded[chapter.id] !== false;
          if (chapterLessons.length === 0) return null;

          return (
            <div
              key={chapter.id}
              className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl overflow-hidden"
            >
              <button
                type="button"
                onClick={() => setExpanded((prev) => ({ ...prev, [chapter.id]: !isOpen }))}
                className="w-full p-5 flex items-center justify-between gap-3 text-left cursor-pointer hover:bg-[#F7F8FC] dark:hover:bg-[#232A45]/60"
              >
                <div>
                  <h3 className="font-display font-bold text-base sm:text-lg text-[#202640] dark:text-[#F3F5FD]">
                    {chapter.title}
                  </h3>
                  <div className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-0.5 tabular-nums">
                    {chapterLessons.length} bài học
                  </div>
                </div>
                {isOpen ? (
                  <ChevronDown size={20} className="text-[#687089]" />
                ) : (
                  <ChevronRight size={20} className="text-[#687089]" />
                )}
              </button>

              {isOpen && (
                <div className="divide-y divide-[#202640]/6 dark:divide-white/8 border-t border-[#202640]/6 dark:border-white/8">
                  {chapterLessons.map((lesson) => {
                    const status = getLessonStatus(state.progressMap[lesson.id]);
                    return (
                      <button
                        key={lesson.id}
                        type="button"
                        onClick={() => pushRoute({ screen: 'lesson', lessonId: lesson.id })}
                        className="w-full p-4 sm:px-5 flex items-center justify-between gap-4 text-left hover:bg-[#F7F8FC] dark:hover:bg-[#232A45]/50 transition-colors cursor-pointer"
                      >
                        <div className="flex items-start sm:items-center gap-3.5 min-w-0">
                          <div className="mt-0.5 sm:mt-0 shrink-0">
                            {status === 'completed' ? (
                              <CheckCircle2 size={22} className="text-[#22A99A]" />
                            ) : status === 'in_progress' ? (
                              <PlayCircle size={22} className="text-[#4F63E6]" />
                            ) : (
                              <Circle size={22} className="text-[#687089]/50" />
                            )}
                          </div>
                          <div className="min-w-0">
                            <div className="font-semibold text-sm sm:text-base text-[#202640] dark:text-[#F3F5FD] leading-snug">
                              {lesson.title}
                            </div>
                            <div className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-1 flex flex-wrap items-center gap-x-2">
                              <span
                                className={
                                  status === 'completed'
                                    ? 'text-[#177A6F] dark:text-[#4AD6C6] font-semibold'
                                    : status === 'in_progress'
                                    ? 'text-[#4F63E6] dark:text-[#8190F7] font-semibold'
                                    : ''
                                }
                              >
                                {status === 'completed'
                                  ? 'Đã hoàn thành'
                                  : status === 'in_progress'
                                  ? 'Đang học'
                                  : 'Chưa học'}
                              </span>
                              {lesson.visibility === ContentVisibility.GroupOnly && (
                                <>
                                  <span aria-hidden="true">·</span>
                                  <span className="inline-flex items-center gap-1">
                                    <Lock size={11} />
                                    Nội dung nhóm
                                  </span>
                                </>
                              )}
                            </div>
                          </div>
                        </div>
                        <ChevronRight size={18} className="text-[#687089] shrink-0" />
                      </button>
                    );
                  })}
                </div>
              )}
            </div>
          );
        })}
      </section>
    </div>
  );
}
