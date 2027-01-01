import React from 'react';
import { ArrowLeft, BookOpen, ChevronRight } from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { COURSES, LESSONS, SUBJECTS, TEACHERS } from '../data/mockCatalog';
import { filterLessons } from '../data/domainLogic';
import { getGradeBand } from '../models/types';
import { CoverArtwork, EmptyStateView, LessonCard, PrimaryButton } from '../components/DesignSystem';

export function TeacherProfileScreen({ teacherId }: { teacherId: string }) {
  const { state, popRoute, pushRoute, toggleFollowTeacher, toggleSaveLesson } = useAppState();
  const teacher = TEACHERS.find((t) => t.id === teacherId);

  if (!teacher) {
    return (
      <EmptyStateView
        title="Không tìm thấy hồ sơ giáo viên"
        description="Hồ sơ giáo viên này hiện không tồn tại."
        actionLabel="Quay lại"
        onAction={popRoute}
      />
    );
  }

  const isFollowed = state.followedTeacherIds.includes(teacher.id);
  const teacherCourses = COURSES.filter((c) => c.teacherId === teacher.id);
  const teacherLessons = filterLessons(LESSONS, state.joinedGroupIds, { teacherId: teacher.id });
  const gradeBand = getGradeBand(state.profile.gradeId);

  const subjectNames = teacher.subjectIds
    .map((id) => SUBJECTS.find((s) => s.id === id)?.name)
    .filter(Boolean)
    .join(' · ');

  return (
    <div className="space-y-8 pb-6">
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
          Hồ sơ giáo viên
        </span>
      </div>

      {/* Header Profile Card */}
      <section className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 flex flex-col md:flex-row md:items-center gap-6 justify-between">
        <div className="flex flex-col sm:flex-row items-start sm:items-center gap-5">
          <img
            src={teacher.avatarURL}
            alt={teacher.name}
            referrerPolicy="no-referrer"
            className="w-24 h-24 rounded-3xl object-cover shrink-0 bg-[#EFF2FA]"
          />
          <div>
            <div className="text-xs font-medium text-[#4F63E6] dark:text-[#8190F7]">
              {teacher.isPrimary ? 'Giáo viên chính' : 'Giáo viên minh họa'}
            </div>
            <h1 className="font-display font-bold text-2xl text-[#202640] dark:text-[#F3F5FD] mt-0.5">
              {teacher.name}
            </h1>
            <p className="text-sm font-medium text-[#687089] dark:text-[#A5AEC8] mt-1">
              {teacher.title}
            </p>
            <div className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-2 flex flex-wrap items-center gap-x-2">
              <span>{subjectNames}</span>
              <span aria-hidden="true">·</span>
              <span>
                Khối lớp {Math.min(...teacher.gradeIds)}–{Math.max(...teacher.gradeIds)}
              </span>
            </div>
          </div>
        </div>

        <PrimaryButton
          variant={isFollowed ? 'outline' : 'primary'}
          gradeBand={gradeBand}
          onClick={() => toggleFollowTeacher(teacher.id)}
        >
          {isFollowed ? 'Bỏ theo dõi' : 'Theo dõi giáo viên'}
        </PrimaryButton>
      </section>

      {/* Bio */}
      <section className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6">
        <h2 className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD]">
          Giới thiệu
        </h2>
        <p className="text-sm sm:text-base text-[#687089] dark:text-[#A5AEC8] mt-2 leading-relaxed">
          {teacher.bio}
        </p>
      </section>

      {/* Courses List */}
      <section className="space-y-3">
        <h2 className="font-display font-bold text-xl text-[#202640] dark:text-[#F3F5FD]">
          Các bộ bài giảng ({teacherCourses.length})
        </h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {teacherCourses.map((course) => {
            const sub = SUBJECTS.find((s) => s.id === course.subjectId);
            const lessonCount = filterLessons(LESSONS, state.joinedGroupIds, {}).filter(
              (l) => l.courseId === course.id
            ).length;
            return (
              <button
                key={course.id}
                type="button"
                onClick={() => pushRoute({ screen: 'course', courseId: course.id })}
                className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-4 flex items-center gap-4 text-left hover:border-[#4F63E6]/45 transition-all cursor-pointer"
              >
                <div className="w-20 h-20 rounded-2xl overflow-hidden shrink-0">
                  <CoverArtwork src={course.coverURL} alt={course.title} theme={course.coverTheme} />
                </div>
                <div className="min-w-0 flex-1">
                  <div className="text-xs font-medium text-[#4F63E6] dark:text-[#8190F7]">
                    {sub?.shortName} · Lớp {course.gradeId}
                  </div>
                  <div className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD] line-clamp-2 mt-0.5">
                    {course.title}
                  </div>
                  <div className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-1 flex items-center gap-1 tabular-nums">
                    <BookOpen size={13} />
                    <span>{lessonCount} bài học</span>
                  </div>
                </div>
                <ChevronRight size={20} className="text-[#687089] shrink-0" />
              </button>
            );
          })}
        </div>
      </section>

      {/* Latest Lessons */}
      <section className="space-y-3">
        <h2 className="font-display font-bold text-xl text-[#202640] dark:text-[#F3F5FD]">
          Các bài giảng mới
        </h2>
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
          {teacherLessons.map((lesson) => (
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
      </section>
    </div>
  );
}
