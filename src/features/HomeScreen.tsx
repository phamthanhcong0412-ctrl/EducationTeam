import React, { useEffect, useRef, useState } from 'react';
import { Bookmark, ChevronDown, ChevronRight, Play, Search } from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import {
  COURSES,
  GRADES,
  LESSONS,
  SUBJECTS,
  TEACHERS,
  getLessonStatus,
  isLessonAccessible,
} from '../data/mockCatalog';
import {
  SubjectInkIllustration,
  getInitials,
  getSubjectPalette,
} from '../components/StitchIllustrations';

/**
 * Màn 1: Trang chủ (tham chiếu trực tiếp Stitch TrangChu.html).
 * Thứ tự ưu tiên:
 * 1. Header gọn: avatar chữ cái, lời chào, dropdown đổi lớp (Lớp 1–6).
 * 2. Tiêu đề lớn "Hôm nay mình học gì?" + ô tìm kiếm lọc tức thì.
 * 3. Thẻ nổi bật nền mực xanh #27293F: "Học tiếp cùng cô" (hoặc bài gợi ý theo lớp).
 * 4. Lưới môn học pastel 2 cột kèm minh họa nét mực.
 * 5. Danh sách dọc "Bài mới của cô" với đường kẻ mảnh.
 */
export function HomeScreen() {
  const { state, setGrade, pushRoute, toggleSaveLesson } = useAppState();
  const [searchInput, setSearchInput] = useState('');
  const [gradeMenuOpen, setGradeMenuOpen] = useState(false);
  const menuRef = useRef<HTMLDivElement | null>(null);

  const gradeId = state.profile.gradeId;

  // Đóng menu chọn lớp khi chạm ra ngoài
  useEffect(() => {
    const handleOutside = (e: MouseEvent) => {
      if (menuRef.current && !menuRef.current.contains(e.target as Node)) {
        setGradeMenuOpen(false);
      }
    };
    document.addEventListener('mousedown', handleOutside);
    return () => document.removeEventListener('mousedown', handleOutside);
  }, []);

  const accessibleAll = LESSONS.filter((l) => isLessonAccessible(l));
  const gradeLessons = accessibleAll.filter((l) => l.gradeId === gradeId);

  // Tìm bài đang học dở mới nhất thuộc lớp hiện tại (nếu không có thì lấy bài đầu tiên của lớp)
  const inProgressEntry = Object.values(state.progressMap)
    .filter((p) => getLessonStatus(p) === 'in_progress')
    .sort((a, b) => new Date(b.updatedAt).getTime() - new Date(a.updatedAt).getTime())
    .map((p) => gradeLessons.find((l) => l.id === p.lessonId))
    .find(Boolean);

  const heroLesson = inProgressEntry ?? gradeLessons[0] ?? null;
  const isContinuing = Boolean(inProgressEntry);
  const heroSubject = heroLesson ? SUBJECTS.find((s) => s.id === heroLesson.subjectId) : undefined;
  const heroTeacher = heroLesson ? TEACHERS.find((t) => t.id === heroLesson.teacherId) : undefined;
  const heroCourse = heroLesson ? COURSES.find((c) => c.id === heroLesson.courseId) : undefined;
  const heroCourseLessons = heroCourse
    ? accessibleAll.filter((l) => l.courseId === heroCourse.id)
    : [];
  const heroDoneCount = heroCourseLessons.filter(
    (l) => state.progressMap[l.id]?.isCompleted
  ).length;
  const heroProgressPct =
    heroCourseLessons.length > 0
      ? Math.round((heroDoneCount / heroCourseLessons.length) * 100)
      : 0;

  // Lọc môn học và bài mới theo từ khóa tìm kiếm
  const q = searchInput.trim().toLowerCase();
  const visibleSubjects = SUBJECTS.filter(
    (s) => !q || s.name.toLowerCase().includes(q)
  );
  const visibleLessons = gradeLessons.filter((lesson) => {
    if (!q) return true;
    const subName = SUBJECTS.find((s) => s.id === lesson.subjectId)?.name.toLowerCase() ?? '';
    const teaName = TEACHERS.find((t) => t.id === lesson.teacherId)?.name.toLowerCase() ?? '';
    return (
      lesson.title.toLowerCase().includes(q) ||
      subName.includes(q) ||
      teaName.includes(q)
    );
  });

  return (
    <div className="flex flex-col gap-7">
      {/* 1. Header nhỏ: avatar chữ cái, lời chào và dropdown chọn lớp */}
      <header className="flex items-center justify-between gap-3">
        <div className="flex items-center gap-3 min-w-0">
          <div
            aria-label={`Học sinh ${state.profile.displayName}`}
            className="inline-flex items-center justify-center w-10 h-10 rounded-full bg-[#F5B7B8] text-[#27293F] font-display font-bold text-[13px] shrink-0"
          >
            {getInitials(state.profile.displayName)}
          </div>
          <div className="flex flex-col min-w-0">
            <span className="text-[13px] font-medium text-[#5A5D72] dark:text-[#A7ABBE] leading-tight">
              Chào {state.profile.displayName},
            </span>
            <span className="font-display font-bold text-[17px] text-[#27293F] dark:text-[#F4F4F8] leading-snug truncate">
              Chúc buổi sáng vui
            </span>
          </div>
        </div>

        {/* Nút dropdown chọn khối lớp 1–6 */}
        <div ref={menuRef} className="relative shrink-0">
          <button
            type="button"
            aria-haspopup="listbox"
            aria-expanded={gradeMenuOpen}
            onClick={() => setGradeMenuOpen((prev) => !prev)}
            className="inline-flex items-center gap-1.5 rounded-full bg-[#F2F2F4] dark:bg-[#23263B] border border-[#E6E6EB] dark:border-white/10 px-3.5 py-2 font-display font-semibold text-[13px] text-[#27293F] dark:text-[#F4F4F8] hover:bg-[#E8E8EC] transition-colors cursor-pointer min-h-[40px]"
          >
            <span>Lớp {gradeId}</span>
            <ChevronDown
              size={15}
              className={`text-[#5A5D72] transition-transform ${gradeMenuOpen ? 'rotate-180' : ''}`}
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
                      className={`w-full text-left px-3 py-2 rounded-[8px] text-[14px] cursor-pointer ${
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

      {/* 2. Tiêu đề lớn & ô tìm kiếm */}
      <section className="flex flex-col gap-4">
        <h1 className="font-display font-extrabold text-[28px] leading-[1.2] tracking-[-0.02em] text-[#27293F] dark:text-[#F4F4F8]">
          Hôm nay mình học gì?
        </h1>

        <div className="flex items-center gap-3 rounded-[12px] bg-[#F2F2F4] dark:bg-[#23263B] px-4 py-3 focus-within:bg-[#E8E8EC] dark:focus-within:bg-[#2E324C] transition-colors">
          <Search size={17} className="text-[#5A5D72] shrink-0" />
          <input
            type="search"
            value={searchInput}
            onChange={(e) => setSearchInput(e.target.value)}
            aria-label="Tìm bài học hoặc môn học"
            placeholder="Tìm bài học, môn học, tên cô..."
            className="w-full bg-transparent border-0 p-0 text-[14px] text-[#27293F] dark:text-[#F4F4F8] placeholder:text-[#5A5D72] focus:outline-none focus:ring-0"
          />
        </div>
      </section>

      {/* 3. Thẻ nổi bật nền mực #27293F: Học tiếp cùng cô */}
      {heroLesson && (
        <section aria-labelledby="continue-heading" className="flex flex-col gap-3">
          <h2
            id="continue-heading"
            className="font-display font-bold text-[17px] text-[#27293F] dark:text-[#F4F4F8]"
          >
            {isContinuing ? 'Học tiếp cùng cô' : 'Bài gợi ý hôm nay'}
          </h2>

          <div className="rounded-[18px] bg-[#27293F] dark:bg-[#1D2036] text-white p-5 flex flex-col gap-4">
            <div className="flex items-start justify-between gap-3">
              <div className="flex flex-col gap-1 min-w-0">
                <span className="text-[12px] font-semibold text-[#F5B7B8]">
                  {heroSubject?.name} · Lớp {heroLesson.gradeId}
                </span>
                <h3 className="font-display font-bold text-[20px] leading-[1.3] text-white">
                  {heroLesson.title}
                </h3>
                {heroTeacher && (
                  <span className="text-[14px] text-[#D4D4DC]">{heroTeacher.name}</span>
                )}
              </div>

              {heroTeacher && (
                <div
                  aria-label={heroTeacher.name}
                  className="inline-flex items-center justify-center w-10 h-10 rounded-full bg-[#F5B7B8] text-[#27293F] font-display font-bold text-[13px] shrink-0"
                >
                  {getInitials(heroTeacher.name)}
                </div>
              )}
            </div>

            {/* Thanh tiến độ bạc hà #8DE2B8 của cả bộ bài */}
            {heroCourseLessons.length > 0 && (
              <div className="flex flex-col gap-2">
                <div className="flex items-center justify-between text-[12px]">
                  <span className="text-[#D4D4DC]">Tiến độ bộ bài</span>
                  <span className="text-white font-semibold tabular-nums">
                    {heroDoneCount} / {heroCourseLessons.length} bài
                  </span>
                </div>
                <div className="w-full h-2 rounded-full bg-[#5A5D72]/70 overflow-hidden">
                  <div
                    className="h-full rounded-full bg-[#8DE2B8] transition-all duration-300"
                    style={{ width: `${heroProgressPct}%` }}
                  />
                </div>
              </div>
            )}

            <div className="flex items-center justify-between pt-1">
              {heroCourse ? (
                <button
                  type="button"
                  onClick={() => pushRoute({ screen: 'course', courseId: heroCourse.id })}
                  className="font-display font-semibold text-[13px] text-[#D4D4DC] underline underline-offset-4 hover:text-white cursor-pointer"
                >
                  Xem bộ bài
                </button>
              ) : (
                <span />
              )}

              <button
                type="button"
                onClick={() => pushRoute({ screen: 'lesson', lessonId: heroLesson.id })}
                className="inline-flex items-center justify-center gap-2 rounded-[12px] bg-[#F5B7B8] text-[#27293F] px-5 py-2.5 font-display font-bold text-[15px] min-h-[44px] active:scale-[0.98] transition-transform cursor-pointer"
              >
                <Play size={15} className="fill-current" />
                <span>{isContinuing ? 'Học tiếp' : 'Bắt đầu học'}</span>
              </button>
            </div>
          </div>
        </section>
      )}

      {/* 4. Lưới môn học pastel 2 cột */}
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

        <div className="grid grid-cols-2 gap-3 items-stretch">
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
                  } else if (heroCourse) {
                    pushRoute({ screen: 'course', courseId: heroCourse.id });
                  }
                }}
                className={`text-left rounded-[18px] ${palette.bg} ${palette.darkBg} p-4 flex flex-col justify-between gap-4 min-h-[128px] active:scale-[0.98] transition-transform cursor-pointer`}
              >
                <div className="w-12 h-12 rounded-[12px] bg-white flex items-center justify-center">
                  <SubjectInkIllustration subjectId={sub.id} className="w-8 h-8" />
                </div>
                <div className="flex flex-col gap-0.5">
                  <span className="font-display font-bold text-[17px] text-[#27293F] dark:text-[#F4F4F8]">
                    {sub.name}
                  </span>
                  <span className="text-[12px] font-semibold text-[#5A5D72] dark:text-[#A7ABBE] tabular-nums">
                    {lessonCount > 0 ? `${lessonCount} bài học` : 'Đang cập nhật'}
                  </span>
                </div>
              </button>
            );
          })}
        </div>
      </section>

      {/* 5. Danh sách dọc "Bài mới của cô" */}
      <section aria-labelledby="new-lessons-heading" className="flex flex-col gap-2">
        <h2
          id="new-lessons-heading"
          className="font-display font-bold text-[17px] text-[#27293F] dark:text-[#F4F4F8]"
        >
          Bài mới của cô
        </h2>

        {visibleLessons.length === 0 ? (
          <p className="text-[14px] text-[#5A5D72] dark:text-[#A7ABBE] py-4">
            Chưa tìm thấy bài học phù hợp. Con thử gõ từ khóa khác hoặc đổi lớp nhé.
          </p>
        ) : (
          <ul className="divide-y divide-[#E6E6EB] dark:divide-white/10">
            {visibleLessons.map((lesson) => {
              const palette = getSubjectPalette(lesson.subjectId);
              const subject = SUBJECTS.find((s) => s.id === lesson.subjectId);
              const teacher = TEACHERS.find((t) => t.id === lesson.teacherId);
              const isSaved = state.savedLessonIds.includes(lesson.id);
              const kindText = lesson.youtubeStatus !== 'none' ? 'Video' : 'Trang đọc';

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
                      <span className="font-display font-bold text-[17px] leading-snug text-[#27293F] dark:text-[#F4F4F8] truncate">
                        {lesson.title}
                      </span>
                      <span className="text-[14px] text-[#5A5D72] dark:text-[#A7ABBE] truncate">
                        {teacher?.name} · {subject?.name}
                      </span>
                      <span className="text-[12px] font-semibold text-[#27293F] dark:text-[#F5B7B8]">
                        {kindText} · {lesson.durationLabel}
                      </span>
                    </div>
                  </button>

                  <button
                    type="button"
                    onClick={() => toggleSaveLesson(lesson.id)}
                    aria-label={isSaved ? 'Bỏ lưu bài' : 'Lưu bài'}
                    className="w-9 h-9 rounded-full flex items-center justify-center text-[#5A5D72] hover:bg-[#F2F2F4] shrink-0 cursor-pointer"
                  >
                    <Bookmark
                      size={16}
                      className={isSaved ? 'fill-[#27293F] text-[#27293F] dark:fill-[#F5B7B8] dark:text-[#F5B7B8]' : ''}
                    />
                  </button>
                  <ChevronRight size={16} className="text-[#5A5D72] shrink-0" />
                </li>
              );
            })}
          </ul>
        )}
      </section>
    </div>
  );
}
