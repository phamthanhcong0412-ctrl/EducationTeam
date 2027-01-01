import React, { useEffect, useState } from 'react';
import { ChevronDown, ChevronRight, Layers, List, Search, SlidersHorizontal, X } from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { CHAPTERS, COURSES, GRADES, LESSONS, SUBJECTS, TEACHERS } from '../data/mockCatalog';
import { filterLessons } from '../data/domainLogic';
import { NetworkSimulationMode, getGradeBand } from '../models/types';
import {
  EmptyStateView,
  ErrorStateView,
  FilterChip,
  LessonCard,
  LoadingSkeleton,
  PrimaryButton,
  TeacherCard,
} from '../components/DesignSystem';

type ContentFilterType = 'video' | 'outline' | 'exercise' | 'pdf';

export function ExploreScreen() {
  const {
    state,
    explorePreset,
    clearExplorePreset,
    pushRoute,
    toggleSaveLesson,
    toggleFollowTeacher,
    updateSettings,
  } = useAppState();

  const [segment, setSegment] = useState<'lessons' | 'teachers'>('lessons');
  const [query, setQuery] = useState('');
  const [gradeId, setGradeId] = useState<number | null>(state.profile.gradeId);
  const [subjectId, setSubjectId] = useState<string | null>(null);
  const [teacherId, setTeacherId] = useState<string | null>(null);
  const [contentTypes, setContentTypes] = useState<ContentFilterType[]>([]);
  const [viewMode, setViewMode] = useState<'all' | 'byChapter'>('all');
  const [showFilterSheet, setShowFilterSheet] = useState(false);
  const [expandedChapters, setExpandedChapters] = useState<Record<string, boolean>>({});
  const [isLoading, setIsLoading] = useState(false);

  // Sync preset when user navigates from Home search or Subject card
  useEffect(() => {
    if (!explorePreset) return;
    if (explorePreset.segment) setSegment(explorePreset.segment);
    if (explorePreset.query !== undefined) setQuery(explorePreset.query);
    if (explorePreset.gradeId !== undefined) setGradeId(explorePreset.gradeId);
    if (explorePreset.subjectId !== undefined) setSubjectId(explorePreset.subjectId);
    if (explorePreset.teacherId !== undefined) setTeacherId(explorePreset.teacherId);
    clearExplorePreset();
  }, [explorePreset, clearExplorePreset]);

  useEffect(() => {
    if (state.settings.networkMode === NetworkSimulationMode.Slow) {
      setIsLoading(true);
      const t = setTimeout(() => setIsLoading(false), 750);
      return () => clearTimeout(t);
    }
    setIsLoading(false);
  }, [state.settings.networkMode, gradeId, subjectId, teacherId]);

  const gradeBand = getGradeBand(state.profile.gradeId);

  const filteredLessons = filterLessons(LESSONS, state.joinedGroupIds, {
    query,
    gradeId,
    subjectId,
    teacherId,
    contentTypes,
  });

  const filteredTeachers = TEACHERS.filter((t) => {
    if (!query.trim()) return true;
    const q = query.trim().toLowerCase();
    return t.name.toLowerCase().includes(q) || t.bio.toLowerCase().includes(q);
  });

  const hasAnyFilter =
    Boolean(query.trim()) ||
    gradeId !== null ||
    subjectId !== null ||
    teacherId !== null ||
    contentTypes.length > 0;

  const clearAllFilters = () => {
    setQuery('');
    setGradeId(null);
    setSubjectId(null);
    setTeacherId(null);
    setContentTypes([]);
  };

  const toggleContentType = (type: ContentFilterType) => {
    setContentTypes((prev) =>
      prev.includes(type) ? prev.filter((x) => x !== type) : [...prev, type]
    );
  };

  const contentTypeLabels: Record<ContentFilterType, string> = {
    video: 'Có Video',
    outline: 'Có Đề cương',
    exercise: 'Có Bài tập',
    pdf: 'Tài liệu PDF',
  };

  // Group lessons by chapter for "Theo chương" mode
  const chapterGroups = CHAPTERS.map((ch) => ({
    chapter: ch,
    course: COURSES.find((c) => c.id === ch.courseId),
    lessons: filteredLessons.filter((l) => l.chapterId === ch.id),
  })).filter((g) => g.lessons.length > 0);

  if (state.settings.networkMode === NetworkSimulationMode.Error) {
    return (
      <div className="py-10">
        <ErrorStateView
          description="Không thể tải danh sách bài giảng và giáo viên lúc này. Hãy thử lại."
          onRetry={() => updateSettings({ networkMode: NetworkSimulationMode.Normal })}
        />
      </div>
    );
  }

  return (
    <div className="space-y-6 pb-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <h1 className="font-display font-bold text-2xl sm:text-3xl text-[#202640] dark:text-[#F3F5FD]">
          Khám phá
        </h1>

        {/* Segmented Control: Bài giảng | Giáo viên */}
        <div
          role="tablist"
          aria-label="Chọn mục khám phá"
          className="inline-flex p-1 rounded-2xl bg-[#EFF2FA] dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 self-start sm:self-auto"
        >
          <button
            type="button"
            role="tab"
            aria-selected={segment === 'lessons'}
            onClick={() => setSegment('lessons')}
            className={`min-h-[42px] px-5 rounded-xl text-sm font-semibold transition-all cursor-pointer whitespace-nowrap ${
              segment === 'lessons'
                ? 'bg-white dark:bg-[#2A3252] text-[#202640] dark:text-[#F3F5FD] shadow-sm'
                : 'text-[#687089] dark:text-[#A5AEC8] hover:text-[#202640] dark:hover:text-white'
            }`}
          >
            Bài giảng
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={segment === 'teachers'}
            onClick={() => setSegment('teachers')}
            className={`min-h-[42px] px-5 rounded-xl text-sm font-semibold transition-all cursor-pointer whitespace-nowrap ${
              segment === 'teachers'
                ? 'bg-white dark:bg-[#2A3252] text-[#202640] dark:text-[#F3F5FD] shadow-sm'
                : 'text-[#687089] dark:text-[#A5AEC8] hover:text-[#202640] dark:hover:text-white'
            }`}
          >
            Giáo viên
          </button>
        </div>
      </div>

      {/* Search + Filter Sheet trigger + Layout toggle */}
      <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-3">
        <div className="relative flex-1">
          <Search
            size={18}
            className="absolute left-4 top-1/2 -translate-y-1/2 text-[#687089] pointer-events-none"
          />
          <input
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={
              segment === 'lessons' ? 'Tìm theo tên bài, nội dung...' : 'Tìm tên thầy cô...'
            }
            className="w-full min-h-[48px] pl-11 pr-4 rounded-2xl bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 text-[#202640] dark:text-[#F3F5FD] placeholder:text-[#687089] focus:outline-none focus:ring-2 focus:ring-[#4F63E6]"
          />
        </div>

        {segment === 'lessons' && (
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => setShowFilterSheet(true)}
              className="min-h-[48px] px-4 rounded-2xl bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 text-sm font-semibold text-[#202640] dark:text-[#F3F5FD] inline-flex items-center gap-2 hover:border-[#4F63E6] cursor-pointer whitespace-nowrap"
            >
              <SlidersHorizontal size={17} />
              <span>Bộ lọc</span>
            </button>

            <div className="inline-flex p-1 rounded-2xl bg-[#EFF2FA] dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10">
              <button
                type="button"
                onClick={() => setViewMode('all')}
                aria-pressed={viewMode === 'all'}
                className={`min-h-[40px] px-3 rounded-xl text-xs font-semibold inline-flex items-center gap-1.5 cursor-pointer whitespace-nowrap ${
                  viewMode === 'all'
                    ? 'bg-white dark:bg-[#2A3252] text-[#202640] dark:text-[#F3F5FD] shadow-sm'
                    : 'text-[#687089] dark:text-[#A5AEC8]'
                }`}
              >
                <List size={15} />
                <span>Tất cả bài</span>
              </button>
              <button
                type="button"
                onClick={() => setViewMode('byChapter')}
                aria-pressed={viewMode === 'byChapter'}
                className={`min-h-[40px] px-3 rounded-xl text-xs font-semibold inline-flex items-center gap-1.5 cursor-pointer whitespace-nowrap ${
                  viewMode === 'byChapter'
                    ? 'bg-white dark:bg-[#2A3252] text-[#202640] dark:text-[#F3F5FD] shadow-sm'
                    : 'text-[#687089] dark:text-[#A5AEC8]'
                }`}
              >
                <Layers size={15} />
                <span>Theo chương</span>
              </button>
            </div>
          </div>
        )}
      </div>

      {/* Active Filter Chips Row */}
      {segment === 'lessons' && hasAnyFilter && (
        <div className="flex flex-wrap items-center gap-2">
          {gradeId !== null && (
            <FilterChip label={`Lớp ${gradeId}`} onRemove={() => setGradeId(null)} />
          )}
          {subjectId && (
            <FilterChip
              label={SUBJECTS.find((s) => s.id === subjectId)?.name || subjectId}
              onRemove={() => setSubjectId(null)}
            />
          )}
          {teacherId && (
            <FilterChip
              label={TEACHERS.find((t) => t.id === teacherId)?.name || teacherId}
              onRemove={() => setTeacherId(null)}
            />
          )}
          {contentTypes.map((ct) => (
            <FilterChip
              key={ct}
              label={contentTypeLabels[ct]}
              onRemove={() => toggleContentType(ct)}
            />
          ))}
          <button
            type="button"
            onClick={clearAllFilters}
            className="min-h-[38px] px-3 text-xs font-semibold text-[#687089] dark:text-[#A5AEC8] hover:text-rose-600 cursor-pointer"
          >
            Xóa bộ lọc
          </button>
        </div>
      )}

      {/* Main Results */}
      {segment === 'lessons' ? (
        isLoading ? (
          <LoadingSkeleton count={6} />
        ) : filteredLessons.length === 0 ? (
          <EmptyStateView
            title="Chưa tìm thấy bài giảng phù hợp"
            description="Thử xóa bớt bộ lọc hoặc chọn khối lớp khác để xem đầy đủ các bài học hiện có nhé."
            actionLabel="Xóa bộ lọc"
            onAction={clearAllFilters}
          />
        ) : viewMode === 'all' ? (
          <div className="space-y-3">
            <div className="text-xs text-[#687089] dark:text-[#A5AEC8] tabular-nums">
              Hiển thị {filteredLessons.length} bài giảng
            </div>
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
              {filteredLessons.map((lesson) => (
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
          </div>
        ) : (
          <div className="space-y-4">
            {chapterGroups.map(({ chapter, course, lessons }) => {
              const isOpen = expandedChapters[chapter.id] !== false;
              return (
                <div
                  key={chapter.id}
                  className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl overflow-hidden"
                >
                  <button
                    type="button"
                    onClick={() =>
                      setExpandedChapters((prev) => ({
                        ...prev,
                        [chapter.id]: !isOpen,
                      }))
                    }
                    className="w-full p-5 flex items-center justify-between gap-3 text-left hover:bg-[#F7F8FC] dark:hover:bg-[#232A45]/60 transition-colors cursor-pointer"
                  >
                    <div>
                      <div className="text-xs font-medium text-[#4F63E6] dark:text-[#8190F7]">
                        {course?.title} · Lớp {course?.gradeId}
                      </div>
                      <h3 className="font-display font-bold text-base sm:text-lg text-[#202640] dark:text-[#F3F5FD] mt-0.5">
                        {chapter.title}
                      </h3>
                    </div>
                    <div className="flex items-center gap-2 shrink-0 text-[#687089]">
                      <span className="text-xs font-medium tabular-nums">{lessons.length} bài</span>
                      {isOpen ? <ChevronDown size={20} /> : <ChevronRight size={20} />}
                    </div>
                  </button>
                  {isOpen && (
                    <div className="p-5 pt-0 grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4 border-t border-[#202640]/6 dark:border-white/8 pt-4">
                      {lessons.map((lesson) => (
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
                  )}
                </div>
              );
            })}
          </div>
        )
      ) : (
        /* Teachers Tab */
        <div className="space-y-4">
          <p className="text-sm text-[#687089] dark:text-[#A5AEC8]">
            Giai đoạn đầu tập trung vào cô giáo chính; kiến trúc đã sẵn sàng hỗ trợ nhiều thầy cô với hồ sơ và bộ bài giảng riêng.
          </p>
          {filteredTeachers.length === 0 ? (
            <EmptyStateView
              title="Không tìm thấy giáo viên"
              description="Thử tìm với từ khóa khác hoặc xem danh sách tất cả giáo viên."
              actionLabel="Xem tất cả"
              onAction={() => setQuery('')}
            />
          ) : (
            <div className="space-y-4">
              {filteredTeachers.map((teacher) => (
                <TeacherCard
                  key={teacher.id}
                  teacher={teacher}
                  isFollowed={state.followedTeacherIds.includes(teacher.id)}
                  onToggleFollow={() => toggleFollowTeacher(teacher.id)}
                  onOpenProfile={() => pushRoute({ screen: 'teacher', teacherId: teacher.id })}
                />
              ))}
            </div>
          )}
        </div>
      )}

      {/* Filter Bottom Sheet / Modal */}
      {showFilterSheet && (
        <div
          className="fixed inset-0 z-50 bg-black/45 backdrop-blur-xs flex items-end sm:items-center justify-center p-0 sm:p-4"
          role="dialog"
          aria-modal="true"
          aria-label="Bộ lọc bài giảng chi tiết"
        >
          <div className="bg-white dark:bg-[#1A2035] w-full sm:max-w-xl rounded-t-3xl sm:rounded-3xl max-h-[88vh] flex flex-col overflow-hidden shadow-xl">
            <div className="p-5 border-b border-[#202640]/8 dark:border-white/10 flex items-center justify-between">
              <h2 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
                Bộ lọc bài giảng
              </h2>
              <button
                type="button"
                onClick={() => setShowFilterSheet(false)}
                className="min-w-[44px] min-h-[44px] rounded-xl flex items-center justify-center text-[#687089] hover:bg-[#EFF2FA] dark:hover:bg-[#232A45] cursor-pointer"
                aria-label="Đóng bộ lọc"
              >
                <X size={20} />
              </button>
            </div>

            <div className="p-5 overflow-y-auto space-y-6">
              {/* Grade */}
              <div>
                <div className="text-sm font-semibold text-[#202640] dark:text-[#F3F5FD] mb-2.5">
                  Khối lớp
                </div>
                <div className="flex flex-wrap gap-2">
                  <button
                    type="button"
                    onClick={() => setGradeId(null)}
                    className={`min-h-[42px] px-4 rounded-xl text-sm font-semibold cursor-pointer ${
                      gradeId === null
                        ? 'bg-[#4F63E6] text-white'
                        : 'bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD]'
                    }`}
                  >
                    Tất cả lớp
                  </button>
                  {GRADES.map((g) => (
                    <button
                      key={g.id}
                      type="button"
                      onClick={() => setGradeId(g.id)}
                      className={`min-h-[42px] px-4 rounded-xl text-sm font-semibold cursor-pointer ${
                        gradeId === g.id
                          ? 'bg-[#4F63E6] text-white'
                          : 'bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD]'
                      }`}
                    >
                      {g.label}
                    </button>
                  ))}
                </div>
              </div>

              {/* Subject */}
              <div>
                <div className="text-sm font-semibold text-[#202640] dark:text-[#F3F5FD] mb-2.5">
                  Môn học
                </div>
                <div className="flex flex-wrap gap-2">
                  <button
                    type="button"
                    onClick={() => setSubjectId(null)}
                    className={`min-h-[42px] px-4 rounded-xl text-sm font-semibold cursor-pointer ${
                      subjectId === null
                        ? 'bg-[#4F63E6] text-white'
                        : 'bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD]'
                    }`}
                  >
                    Tất cả môn
                  </button>
                  {SUBJECTS.map((s) => (
                    <button
                      key={s.id}
                      type="button"
                      onClick={() => setSubjectId(s.id)}
                      className={`min-h-[42px] px-4 rounded-xl text-sm font-semibold cursor-pointer ${
                        subjectId === s.id
                          ? 'bg-[#4F63E6] text-white'
                          : 'bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD]'
                      }`}
                    >
                      {s.name}
                    </button>
                  ))}
                </div>
              </div>

              {/* Teacher */}
              <div>
                <div className="text-sm font-semibold text-[#202640] dark:text-[#F3F5FD] mb-2.5">
                  Giáo viên
                </div>
                <div className="flex flex-wrap gap-2">
                  <button
                    type="button"
                    onClick={() => setTeacherId(null)}
                    className={`min-h-[42px] px-4 rounded-xl text-sm font-semibold cursor-pointer ${
                      teacherId === null
                        ? 'bg-[#4F63E6] text-white'
                        : 'bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD]'
                    }`}
                  >
                    Tất cả giáo viên
                  </button>
                  {TEACHERS.map((t) => (
                    <button
                      key={t.id}
                      type="button"
                      onClick={() => setTeacherId(t.id)}
                      className={`min-h-[42px] px-4 rounded-xl text-sm font-semibold cursor-pointer ${
                        teacherId === t.id
                          ? 'bg-[#4F63E6] text-white'
                          : 'bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD]'
                      }`}
                    >
                      {t.name}
                    </button>
                  ))}
                </div>
              </div>

              {/* Content Type */}
              <div>
                <div className="text-sm font-semibold text-[#202640] dark:text-[#F3F5FD] mb-2.5">
                  Loại nội dung
                </div>
                <div className="flex flex-wrap gap-2">
                  {(['video', 'outline', 'exercise', 'pdf'] as ContentFilterType[]).map((ct) => {
                    const active = contentTypes.includes(ct);
                    return (
                      <button
                        key={ct}
                        type="button"
                        onClick={() => toggleContentType(ct)}
                        className={`min-h-[42px] px-4 rounded-xl text-sm font-semibold cursor-pointer ${
                          active
                            ? 'bg-[#22A99A] text-white'
                            : 'bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD]'
                        }`}
                      >
                        {contentTypeLabels[ct]}
                      </button>
                    );
                  })}
                </div>
              </div>
            </div>

            <div className="p-4 border-t border-[#202640]/8 dark:border-white/10 flex items-center justify-between gap-3">
              <button
                type="button"
                onClick={clearAllFilters}
                className="min-h-[46px] px-4 rounded-2xl text-sm font-semibold text-[#687089] hover:text-[#202640] dark:hover:text-white cursor-pointer"
              >
                Đặt lại
              </button>
              <PrimaryButton onClick={() => setShowFilterSheet(false)}>
                Áp dụng ({filteredLessons.length} bài)
              </PrimaryButton>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
