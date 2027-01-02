import React, { useEffect, useRef, useState } from 'react';
import { Bookmark, ChevronDown, ChevronRight, Play, Search, WifiOff } from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { COURSES, GRADES, LESSONS, OUTLINES, SUBJECTS, TEACHERS } from '../data/mockCatalog';
import { filterLessons, getLessonStatus } from '../data/domainLogic';
import { NetworkSimulationMode, OutlineFormat } from '../models/types';
import { ErrorStateView } from '../components/DesignSystem';
import {
  SubjectInkIllustration,
  getInitials,
  getSubjectPalette,
} from '../components/StitchIllustrations';

export function HomeScreen() {
  const {
    state,
    setGrade,
    setActiveTab,
    pushRoute,
    openExploreWithFilter,
    toggleSaveLesson,
    updateSettings,
  } = useAppState();

  const [searchInput, setSearchInput] = useState('');
  const [gradeMenuOpen, setGradeMenuOpen] = useState(false);
  const [isLoading, setIsLoading] = useState(state.settings.networkMode === NetworkSimulationMode.Slow);
  const menuRef = useRef<HTMLDivElement | null>(null);

  const gradeId = state.profile.gradeId;

  useEffect(() => {
    if (state.settings.networkMode === NetworkSimulationMode.Slow) {
      setIsLoading(true);
      const t = setTimeout(() => setIsLoading(false), 700);
      return () => clearTimeout(t);
    }
    setIsLoading(false);
  }, [state.settings.networkMode, gradeId]);

  useEffect(() => {
    const handleOutside = (e: MouseEvent) => {
      if (menuRef.current && !menuRef.current.contains(e.target as Node)) {
        setGradeMenuOpen(false);
      }
    };
    document.addEventListener('mousedown', handleOutside);
    return () => document.removeEventListener('mousedown', handleOutside);
  }, []);

  const primaryTeacher = TEACHERS.find((t) => t.isPrimary) || TEACHERS[0];
  const accessibleAll = filterLessons(LESSONS, state.joinedGroupIds, {});
  const gradeLessons = filterLessons(LESSONS, state.joinedGroupIds, { gradeId });
  const gradeSubjects = SUBJECTS.filter((s) => s.gradeIds.includes(gradeId));

  // Prioritize the most recently studied in-progress lesson across history.
  const inProgressEntries = Object.values(state.progressMap)
    .filter((p) => getLessonStatus(p) === 'in_progress')
    .sort((a, b) => new Date(b.updatedAt).getTime() - new Date(a.updatedAt).getTime());

  const continueItem = inProgressEntries
    .map((entry) => ({
      progress: entry,
      lesson: accessibleAll.find((l) => l.id === entry.lessonId),
    }))
    .find((item) => Boolean(item.lesson));

  const heroLesson = continueItem?.lesson ?? gradeLessons[0] ?? null;
  const isContinuing = Boolean(continueItem?.lesson);
  const heroSubject = heroLesson ? SUBJECTS.find((s) => s.id === heroLesson.subjectId) : undefined;
  const heroTeacher = heroLesson
    ? TEACHERS.find((t) => t.id === heroLesson.teacherId)
    : primaryTeacher;
  const heroCourse = heroLesson
    ? COURSES.find((c) => c.id === heroLesson.courseId)
    : COURSES.find((c) => c.gradeId === gradeId);

  const heroCourseLessons = heroCourse
    ? accessibleAll.filter((l) => l.courseId === heroCourse.id)
    : [];
  const heroCompletedCount = heroCourseLessons.filter(
    (l) => state.progressMap[l.id]?.isCompleted
  ).length;
  const heroProgressRatio =
    heroCourseLessons.length > 0 ? heroCompletedCount / heroCourseLessons.length : 0;

  // Live filtering matching Stitch TrangChu.html
  const query = searchInput.trim().toLowerCase();
  const visibleSubjects = gradeSubjects.filter((sub) => {
    if (!query) return true;
    return (
      sub.name.toLowerCase().includes(query) ||
      sub.shortName.toLowerCase().includes(query)
    );
  });

  const visibleLessons = gradeLessons.filter((lesson) => {
    if (!query) return true;
    const sub = SUBJECTS.find((s) => s.id === lesson.subjectId)?.name.toLowerCase() || '';
    const tea = TEACHERS.find((t) => t.id === lesson.teacherId)?.name.toLowerCase() || '';
    return (
      lesson.title.toLowerCase().includes(query) ||
      sub.includes(query) ||
      tea.includes(query)
    );
  });

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (query) {
      openExploreWithFilter({ query: searchInput, gradeId, segment: 'lessons' });
    }
  };

  if (state.settings.networkMode === NetworkSimulationMode.Error) {
    return (
      <div className="py-10">
        <ErrorStateView
          description="Máy chủ bài giảng tạm thời phản hồi chậm. Hãy thử tải lại trang chủ."
          onRetry={() => updateSettings({ networkMode: NetworkSimulationMode.Normal })}
        />
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-7">
      {/* 1. Compact Header: Initials Avatar + Greeting + Grade Dropdown Pill */}
      <header className="flex items-center justify-between gap-3">
        <div className="flex items-center gap-3 min-w-0">
          <button
            type="button"
            onClick={() => setActiveTab('profile')}
            aria-label={`Hồ sơ học sinh ${state.profile.displayName}`}
            className="inline-flex items-center justify-center w-10 h-10 rounded-full bg-[#F5B7B8] text-[#27293F] font-display font-bold text-[13px] shrink-0 transition-transform active:scale-95 cursor-pointer"
          >
            {getInitials(state.profile.displayName)}
          </button>
          <div className="flex flex-col min-w-0">
            <span className="text-[13px] font-medium text-[#5A5D72] dark:text-[#A7ABBE] leading-tight">
              Chào {state.profile.displayName},
            </span>
            <span className="font-display font-bold text-[17px] text-[#27293F] dark:text-[#F4F4F8] leading-snug truncate">
              Chúc buổi sáng vui
            </span>
          </div>
        </div>

        <div ref={menuRef} className="relative shrink-0">
          <button
            type="button"
            aria-haspopup="listbox"
            aria-expanded={gradeMenuOpen}
            onClick={() => setGradeMenuOpen((prev) => !prev)}
            className="inline-flex items-center gap-1.5 rounded-full bg-[#F2F2F4] dark:bg-[#23263B] border border-[#E6E6EB] dark:border-white/10 px-3.5 py-2 font-display font-semibold text-[13px] text-[#27293F] dark:text-[#F4F4F8] hover:bg-[#E8E8EC] dark:hover:bg-[#2E324C] transition-colors cursor-pointer min-h-[40px]"
          >
            <span>Lớp {gradeId}</span>
            <ChevronDown
              size={16}
              className={`text-[#5A5D72] dark:text-[#A7ABBE] transition-transform ${
                gradeMenuOpen ? 'rotate-180' : ''
              }`}
            />
          </button>

          {gradeMenuOpen && (
            <ul
              role="listbox"
              aria-label="Chọn lớp học"
              className="absolute right-0 mt-2 w-32 rounded-[14px] bg-white dark:bg-[#1C1F33] border border-[#E6E6EB] dark:border-white/10 p-1.5 z-30 shadow-lg flex flex-col gap-0.5"
            >
              {GRADES.map((g) => {
                const active = g.id === gradeId;
                return (
                  <li key={g.id}>
                    <button
                      type="button"
                      role="option"
                      aria-selected={active}
                      onClick={() => {
                        setGrade(g.id);
                        setGradeMenuOpen(false);
                      }}
                      className={`w-full text-left px-3 py-2 rounded-[8px] text-[14px] transition-colors cursor-pointer ${
                        active
                          ? 'bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8] font-semibold'
                          : 'text-[#27293F] dark:text-[#F4F4F8] hover:bg-[#F2F2F4] dark:hover:bg-[#23263B]'
                      }`}
                    >
                      {g.label}
                    </button>
                  </li>
                );
              })}
            </ul>
          )}
        </div>
      </header>

      {/* 2. Big Display Headline + Clean Search Bar */}
      <section className="flex flex-col gap-4">
        <h1 className="font-display font-extrabold text-[28px] sm:text-[34px] leading-[1.2] tracking-[-0.02em] text-[#27293F] dark:text-[#F4F4F8]">
          Hôm nay mình học gì?
        </h1>

        <form
          role="search"
          onSubmit={handleSearchSubmit}
          className="flex items-center gap-3 rounded-[12px] bg-[#F2F2F4] dark:bg-[#23263B] px-4 py-3 transition-colors focus-within:bg-[#E8E8EC] dark:focus-within:bg-[#2E324C]"
        >
          <Search size={17} className="text-[#5A5D72] dark:text-[#A7ABBE] shrink-0" />
          <input
            type="search"
            value={searchInput}
            onChange={(e) => setSearchInput(e.target.value)}
            aria-label="Tìm bài học hoặc môn học"
            placeholder="Tìm bài học, môn học, tên cô..."
            className="w-full bg-transparent border-0 p-0 text-[14px] text-[#27293F] dark:text-[#F4F4F8] placeholder:text-[#5A5D72] dark:placeholder:text-[#A7ABBE] focus:outline-none focus:ring-0"
          />
        </form>
      </section>

      {state.settings.networkMode === NetworkSimulationMode.Offline && (
        <div className="rounded-[12px] bg-[#FEF8D4] dark:bg-[#312E1F] px-4 py-3 text-[13px] text-[#27293F] dark:text-[#F9E368] flex items-center gap-2.5">
          <WifiOff size={16} className="shrink-0" />
          <span>Đang ngoại tuyến — con vẫn mở được bài và PDF đã lưu trong Thư viện.</span>
        </div>
      )}

      {/* 3. Featured Ink Navy Card: Học tiếp cùng cô (or Gợi ý hôm nay) */}
      {heroLesson && (
        <section aria-labelledby="continue-heading" className="flex flex-col gap-3">
          <h2
            id="continue-heading"
            className="font-display font-bold text-[17px] text-[#27293F] dark:text-[#F4F4F8]"
          >
            {isContinuing ? 'Học tiếp cùng cô' : 'Bài gợi ý hôm nay'}
          </h2>

          <div className="rounded-[18px] bg-[#27293F] dark:bg-[#1D2036] border border-transparent dark:border-white/10 text-white p-5 flex flex-col gap-4">
            <div className="flex items-start justify-between gap-3">
              <div className="flex flex-col gap-1 min-w-0">
                <span className="text-[12px] font-semibold text-[#F5B7B8]">
                  {heroSubject?.name || 'Bài giảng'} · Lớp {heroLesson.gradeId}
                </span>
                <h3 className="font-display font-bold text-[20px] leading-[1.3] text-white">
                  {heroLesson.title}
                </h3>
                {heroTeacher && (
                  <span className="text-[14px] text-[#D4D4DC]">{heroTeacher.name}</span>
                )}
              </div>

              {heroTeacher && (
                <button
                  type="button"
                  onClick={() => pushRoute({ screen: 'teacher', teacherId: heroTeacher.id })}
                  aria-label={`Xem hồ sơ ${heroTeacher.name}`}
                  className="inline-flex items-center justify-center w-10 h-10 rounded-full bg-[#F5B7B8] text-[#27293F] font-display font-bold text-[13px] shrink-0 cursor-pointer transition-transform active:scale-95"
                >
                  {getInitials(heroTeacher.name)}
                </button>
              )}
            </div>

            {heroCourseLessons.length > 0 && (
              <div className="flex flex-col gap-2">
                <div className="flex items-center justify-between text-[12px]">
                  <span className="text-[#D4D4DC]">Tiến độ bộ bài</span>
                  <span className="text-white font-semibold tabular-nums">
                    {heroCompletedCount} / {heroCourseLessons.length} bài
                  </span>
                </div>
                <div className="w-full h-2 rounded-full bg-[#5A5D72]/70 overflow-hidden">
                  <div
                    className="h-full rounded-full bg-[#8DE2B8] transition-all duration-300"
                    style={{
                      width: `${Math.max(isContinuing ? 15 : 0, Math.round(heroProgressRatio * 100))}%`,
                    }}
                  />
                </div>
              </div>
            )}

            <div className="flex items-center justify-between gap-3 pt-1">
              {heroCourse ? (
                <button
                  type="button"
                  onClick={() => pushRoute({ screen: 'course', courseId: heroCourse.id })}
                  className="font-display font-semibold text-[13px] text-[#D4D4DC] underline underline-offset-4 hover:text-white transition-colors cursor-pointer min-h-[40px]"
                >
                  Xem bộ bài
                </button>
              ) : (
                <span />
              )}

              <button
                type="button"
                onClick={() => pushRoute({ screen: 'lesson', lessonId: heroLesson.id })}
                className="inline-flex items-center justify-center gap-2 rounded-[12px] bg-[#F5B7B8] text-[#27293F] px-5 py-2.5 font-display font-bold text-[15px] min-h-[44px] transition-transform active:scale-[0.98] hover:bg-[#F7C6C7] cursor-pointer"
              >
                <Play size={15} className="fill-current" />
                <span>{isContinuing ? 'Học tiếp' : 'Bắt đầu học'}</span>
              </button>
            </div>
          </div>
        </section>
      )}

      {/* 4. Subjects Grid — Pastel tiles with white ink-illustration box */}
      <section aria-labelledby="subjects-heading" className="flex flex-col gap-3">
        <div className="flex items-baseline justify-between">
          <h2
            id="subjects-heading"
            className="font-display font-bold text-[17px] text-[#27293F] dark:text-[#F4F4F8]"
          >
            Các môn học
          </h2>
          <span className="text-[12px] font-semibold text-[#5A5D72] dark:text-[#A7ABBE]">
            Chương trình Lớp {gradeId}
          </span>
        </div>

        <div className="grid grid-cols-2 md:grid-cols-4 gap-3 items-stretch">
          {visibleSubjects.map((sub) => {
            const palette = getSubjectPalette(sub.id);
            const lessonCount = gradeLessons.filter((l) => l.subjectId === sub.id).length;
            const courseForSubject = COURSES.find(
              (c) => c.gradeId === gradeId && c.subjectId === sub.id
            );
            return (
              <button
                key={sub.id}
                type="button"
                onClick={() => {
                  if (courseForSubject) {
                    pushRoute({ screen: 'course', courseId: courseForSubject.id });
                  } else {
                    openExploreWithFilter({ gradeId, subjectId: sub.id, segment: 'lessons' });
                  }
                }}
                className={`text-left rounded-[18px] ${palette.bg} ${palette.darkBg} p-4 flex flex-col justify-between gap-4 min-h-[128px] transition-transform active:scale-[0.98] cursor-pointer`}
              >
                <div className="w-12 h-12 rounded-[12px] bg-white flex items-center justify-center shrink-0">
                  <SubjectInkIllustration subjectId={sub.id} className="w-8 h-8" />
                </div>
                <div className="flex flex-col gap-0.5 min-w-0">
                  <span className="font-display font-bold text-[17px] leading-snug text-[#27293F] dark:text-[#F4F4F8] truncate">
                    {sub.name}
                  </span>
                  <span className="text-[12px] font-semibold text-[#5A5D72] dark:text-[#A7ABBE] tabular-nums">
                    {lessonCount > 0 ? `${lessonCount} bài giảng` : 'Đang cập nhật'}
                  </span>
                </div>
              </button>
            );
          })}
        </div>
      </section>

      {/* 5. Bài mới của cô — Clean hairline vertical list matching Stitch */}
      <section aria-labelledby="new-lessons-heading" className="flex flex-col gap-2">
        <div className="flex items-center justify-between">
          <h2
            id="new-lessons-heading"
            className="font-display font-bold text-[17px] text-[#27293F] dark:text-[#F4F4F8]"
          >
            Bài mới của cô
          </h2>
          <button
            type="button"
            onClick={() => openExploreWithFilter({ gradeId, segment: 'lessons' })}
            className="text-[13px] font-semibold text-[#5A5D72] dark:text-[#A7ABBE] hover:text-[#27293F] dark:hover:text-white cursor-pointer min-h-[36px]"
          >
            Xem tất cả
          </button>
        </div>

        {isLoading ? (
          <div className="divide-y divide-[#E6E6EB] dark:divide-white/10 animate-pulse">
            {[1, 2, 3].map((i) => (
              <div key={i} className="flex items-center gap-3.5 py-3.5">
                <div className="w-14 h-14 rounded-[12px] bg-[#F2F2F4] dark:bg-[#23263B] shrink-0" />
                <div className="flex-1 space-y-2">
                  <div className="h-4 bg-[#F2F2F4] dark:bg-[#23263B] rounded w-2/3" />
                  <div className="h-3 bg-[#F2F2F4] dark:bg-[#23263B] rounded w-1/2" />
                </div>
              </div>
            ))}
          </div>
        ) : visibleLessons.length === 0 ? (
          <p className="text-[14px] text-[#5A5D72] dark:text-[#A7ABBE] py-5">
            Chưa tìm thấy bài học phù hợp. Con thử gõ từ khóa khác hoặc đổi khối lớp nhé.
          </p>
        ) : (
          <ul className="divide-y divide-[#E6E6EB] dark:divide-white/10">
            {visibleLessons.map((lesson) => {
              const palette = getSubjectPalette(lesson.subjectId);
              const subject = SUBJECTS.find((s) => s.id === lesson.subjectId);
              const teacher = TEACHERS.find((t) => t.id === lesson.teacherId);
              const outline = lesson.outlineId ? OUTLINES[lesson.outlineId] : undefined;
              const isSaved = state.savedLessonIds.includes(lesson.id);

              const kindLabel =
                lesson.youtubeStatus !== 'none'
                  ? 'Video'
                  : outline && outline.format !== OutlineFormat.None
                  ? 'Trang đọc'
                  : lesson.exerciseSetId
                  ? 'Luyện tập'
                  : 'Bài học';

              return (
                <li key={lesson.id} className="flex items-center gap-2 py-3.5">
                  <button
                    type="button"
                    onClick={() => pushRoute({ screen: 'lesson', lessonId: lesson.id })}
                    className="flex items-center gap-3.5 min-w-0 flex-1 text-left hover:opacity-80 transition-opacity cursor-pointer"
                  >
                    <div
                      className={`w-14 h-14 rounded-[12px] ${palette.bg} ${palette.darkBg} flex items-center justify-center shrink-0`}
                    >
                      <SubjectInkIllustration subjectId={lesson.subjectId} className="w-8 h-8" />
                    </div>
                    <div className="flex flex-col gap-0.5 min-w-0 flex-1">
                      <span className="font-display font-bold text-[17px] leading-snug text-[#27293F] dark:text-[#F4F4F8] line-clamp-1">
                        {lesson.title}
                      </span>
                      <span className="text-[14px] text-[#5A5D72] dark:text-[#A7ABBE] truncate">
                        {teacher?.name} · {subject?.name}
                      </span>
                      <span className="text-[12px] font-semibold text-[#27293F] dark:text-[#F5B7B8]">
                        {kindLabel}
                        {lesson.durationLabel ? ` · ${lesson.durationLabel}` : ''}
                      </span>
                    </div>
                  </button>

                  <button
                    type="button"
                    onClick={() => toggleSaveLesson(lesson.id)}
                    aria-label={isSaved ? 'Bỏ lưu bài' : 'Lưu bài'}
                    aria-pressed={isSaved}
                    className="w-10 h-10 rounded-full flex items-center justify-center text-[#5A5D72] dark:text-[#A7ABBE] hover:bg-[#F2F2F4] dark:hover:bg-[#23263B] shrink-0 cursor-pointer"
                  >
                    <Bookmark
                      size={17}
                      className={isSaved ? 'fill-[#27293F] text-[#27293F] dark:fill-[#F5B7B8] dark:text-[#F5B7B8]' : ''}
                    />
                  </button>

                  <button
                    type="button"
                    aria-label={`Mở ${lesson.title}`}
                    onClick={() => pushRoute({ screen: 'lesson', lessonId: lesson.id })}
                    className="p-1 text-[#5A5D72] dark:text-[#A7ABBE] shrink-0 cursor-pointer"
                  >
                    <ChevronRight size={17} />
                  </button>
                </li>
              );
            })}
          </ul>
        )}
      </section>
    </div>
  );
}
