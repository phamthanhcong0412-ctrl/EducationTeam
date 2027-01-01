import React, { useEffect, useState } from 'react';
import { ArrowRight, BookOpenCheck, Play, Search, Sparkles } from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { LESSONS, SUBJECTS, TEACHERS } from '../data/mockCatalog';
import { filterLessons, getLessonStatus } from '../data/domainLogic';
import { GradeBand, NetworkSimulationMode, getGradeBand } from '../models/types';
import { StudentAvatar } from '../components/StudentAvatar';
import {
  AudioGuideButton,
  ErrorStateView,
  GradeSelector,
  LessonCard,
  LoadingSkeleton,
  PrimaryButton,
  ProgressIndicator,
  SubjectCard,
  TeacherCard,
} from '../components/DesignSystem';
import { speakVietnameseGuide, stopVietnameseGuide } from '../services/speechGuide';

export function HomeScreen() {
  const {
    state,
    setGrade,
    pushRoute,
    openExploreWithFilter,
    toggleSaveLesson,
    toggleFollowTeacher,
    updateSettings,
  } = useAppState();

  const [searchInput, setSearchInput] = useState('');
  const [isLoading, setIsLoading] = useState(state.settings.networkMode === NetworkSimulationMode.Slow);
  const [speaking, setSpeaking] = useState(false);

  const gradeId = state.profile.gradeId;
  const gradeBand = getGradeBand(gradeId);
  const isEarly = gradeBand === GradeBand.Early;
  const isUpper = gradeBand === GradeBand.Upper;

  useEffect(() => {
    if (state.settings.networkMode === NetworkSimulationMode.Slow) {
      setIsLoading(true);
      const t = setTimeout(() => setIsLoading(false), 900);
      return () => clearTimeout(t);
    }
    setIsLoading(false);
  }, [state.settings.networkMode, gradeId]);

  useEffect(() => () => stopVietnameseGuide(), []);

  const primaryTeacher = TEACHERS.find((t) => t.isPrimary) || TEACHERS[0];
  const accessibleAll = filterLessons(LESSONS, state.joinedGroupIds, {});
  const gradeLessons = filterLessons(LESSONS, state.joinedGroupIds, { gradeId });
  const gradeSubjects = SUBJECTS.filter((s) => s.gradeIds.includes(gradeId));

  // "Tiếp tục học" ONLY appears when there is at least one in-progress lesson
  const inProgressEntries = Object.values(state.progressMap)
    .filter((p) => getLessonStatus(p) === 'in_progress')
    .sort((a, b) => new Date(b.updatedAt).getTime() - new Date(a.updatedAt).getTime());

  const continueLesson = inProgressEntries
    .map((entry) => ({
      progress: entry,
      lesson: accessibleAll.find((l) => l.id === entry.lessonId),
    }))
    .find((item) => Boolean(item.lesson));

  const quickPracticeLesson =
    gradeLessons.find((l) => Boolean(l.exerciseSetId)) ||
    accessibleAll.find((l) => Boolean(l.exerciseSetId));

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    openExploreWithFilter({ query: searchInput, gradeId, segment: 'lessons' });
  };

  const handleAudioWelcome = () => {
    if (speaking) {
      stopVietnameseGuide();
      setSpeaking(false);
      return;
    }
    const text = `Chào ${state.profile.displayName}! Con đang ở Lớp ${gradeId}. Hôm nay con hãy chọn một môn học hoặc bấm Xem bài để học cùng cô Lan nhé.`;
    speakVietnameseGuide(text, state.settings.soundEnabled, setSpeaking);
  };

  if (state.settings.networkMode === NetworkSimulationMode.Error) {
    return (
      <div className="py-10">
        <ErrorStateView
          description="Máy chủ bài giảng tạm thời phản hồi chậm. Hãy kiểm tra lại hoặc thử tải lại trang chủ."
          onRetry={() => updateSettings({ networkMode: NetworkSimulationMode.Normal })}
        />
      </div>
    );
  }

  return (
    <div className="space-y-8 pb-6">
      {/* 1. Greeting & Avatar + Grade Switcher */}
      <section className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3.5">
            <StudentAvatar avatarId={state.profile.avatarId} size={isEarly ? 56 : 48} />
            <div>
              <p className="text-sm text-[#687089] dark:text-[#A5AEC8]">
                {isEarly ? 'Chào con yêu,' : isUpper ? 'Chào mừng trở lại,' : 'Chào con,'}
              </p>
              <h1 className="font-display font-bold text-2xl sm:text-3xl text-[#202640] dark:text-[#F3F5FD] leading-tight">
                {state.profile.displayName}
              </h1>
            </div>
          </div>

          {isEarly && (
            <AudioGuideButton
              speaking={speaking}
              onClick={handleAudioWelcome}
              label="Nghe cô hướng dẫn"
            />
          )}
        </div>

        {/* Grade Chip Switcher (preserves saved items & history) */}
        <div className="space-y-2">
          <div className="text-xs font-medium text-[#687089] dark:text-[#A5AEC8]">
            Khối lớp hiện tại — chạm để đổi lớp nhanh
          </div>
          <GradeSelector selectedGradeId={gradeId} onSelect={setGrade} compact />
        </div>
      </section>

      {/* 2. Search Bar */}
      <form onSubmit={handleSearchSubmit} className="relative">
        <Search
          size={20}
          className="absolute left-4 top-1/2 -translate-y-1/2 text-[#687089] dark:text-[#A5AEC8] pointer-events-none"
        />
        <input
          type="search"
          value={searchInput}
          onChange={(e) => setSearchInput(e.target.value)}
          placeholder={
            isEarly
              ? 'Tìm bài học của lớp con...'
              : 'Tìm bài giảng, chương học hoặc tên thầy cô...'
          }
          aria-label="Tìm kiếm bài giảng"
          className="w-full min-h-[52px] pl-12 pr-28 rounded-2xl bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 text-[#202640] dark:text-[#F3F5FD] placeholder:text-[#687089] focus:outline-none focus:ring-2 focus:ring-[#4F63E6]"
        />
        <button
          type="submit"
          className="absolute right-2 top-1/2 -translate-y-1/2 min-h-[40px] px-4 rounded-xl bg-[#4F63E6] hover:bg-[#3F52D6] text-white text-sm font-semibold cursor-pointer transition-colors"
        >
          Tìm bài
        </button>
      </form>

      {state.settings.networkMode === NetworkSimulationMode.Offline && (
        <div className="bg-[#FFCB66]/25 dark:bg-[#FFCB66]/15 border border-[#FFCB66]/50 rounded-2xl p-4 text-sm text-[#202640] dark:text-[#FFE3A6]">
          Đang ở chế độ ngoại tuyến. Con vẫn có thể mở lại các tài liệu PDF đã tải trong mục Thư viện.
        </div>
      )}

      {/* 3. Continue Learning (STRICTLY rendered only when progress exists) */}
      {continueLesson && continueLesson.lesson && (
        <section aria-labelledby="continue-heading">
          <h2
            id="continue-heading"
            className="font-display font-bold text-lg sm:text-xl text-[#202640] dark:text-[#F3F5FD] mb-3"
          >
            Tiếp tục học
          </h2>
          <div className="bg-white dark:bg-[#1A2035] border border-[#4F63E6]/25 rounded-3xl p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
            <div className="space-y-2 flex-1 min-w-0">
              <div className="text-xs font-medium text-[#4F63E6] dark:text-[#8190F7]">
                Lớp {continueLesson.lesson.gradeId} · Đang học dở
              </div>
              <h3 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD] leading-snug">
                {continueLesson.lesson.title}
              </h3>
              <div className="max-w-md pt-1">
                <ProgressIndicator
                  value={
                    continueLesson.progress.videoProgress > 0
                      ? continueLesson.progress.videoProgress
                      : 0.45
                  }
                  label="Tiến độ xem & luyện tập"
                />
              </div>
            </div>
            <PrimaryButton
              gradeBand={gradeBand}
              onClick={() =>
                pushRoute({ screen: 'lesson', lessonId: continueLesson.lesson!.id })
              }
            >
              <Play size={18} />
              <span>Học tiếp</span>
            </PrimaryButton>
          </div>
        </section>
      )}

      {/* 4. Primary Teacher Card (Cô Lan) */}
      <section aria-labelledby="teacher-heading">
        <div className="flex items-center justify-between mb-3">
          <h2
            id="teacher-heading"
            className="font-display font-bold text-lg sm:text-xl text-[#202640] dark:text-[#F3F5FD]"
          >
            Học cùng cô giáo chính
          </h2>
          <button
            type="button"
            onClick={() => openExploreWithFilter({ segment: 'teachers' })}
            className="text-sm font-semibold text-[#4F63E6] dark:text-[#8190F7] hover:underline cursor-pointer min-h-[44px] inline-flex items-center"
          >
            Xem thầy cô khác
          </button>
        </div>
        <TeacherCard
          teacher={primaryTeacher}
          featured
          isFollowed={state.followedTeacherIds.includes(primaryTeacher.id)}
          onToggleFollow={() => toggleFollowTeacher(primaryTeacher.id)}
          onOpenProfile={() => pushRoute({ screen: 'teacher', teacherId: primaryTeacher.id })}
        />
      </section>

      {/* 5. Subject Grid adapted for current Grade */}
      <section aria-labelledby="subjects-heading">
        <h2
          id="subjects-heading"
          className="font-display font-bold text-lg sm:text-xl text-[#202640] dark:text-[#F3F5FD] mb-3"
        >
          Môn học Lớp {gradeId}
        </h2>
        <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-3.5 sm:gap-4">
          {gradeSubjects.map((sub) => {
            const count = gradeLessons.filter((l) => l.subjectId === sub.id).length;
            return (
              <SubjectCard
                key={sub.id}
                subject={sub}
                lessonCount={count}
                gradeBand={gradeBand}
                onClick={() =>
                  openExploreWithFilter({ gradeId, subjectId: sub.id, segment: 'lessons' })
                }
              />
            );
          })}
        </div>
      </section>

      {/* 6. New Lessons from Teachers for current Grade */}
      <section aria-labelledby="new-lessons-heading">
        <div className="flex items-center justify-between mb-3">
          <h2
            id="new-lessons-heading"
            className="font-display font-bold text-lg sm:text-xl text-[#202640] dark:text-[#F3F5FD]"
          >
            Bài mới của cô (Lớp {gradeId})
          </h2>
          <button
            type="button"
            onClick={() => openExploreWithFilter({ gradeId, segment: 'lessons' })}
            className="text-sm font-semibold text-[#4F63E6] dark:text-[#8190F7] hover:underline cursor-pointer min-h-[44px] inline-flex items-center gap-1"
          >
            <span>Xem tất cả</span>
            <ArrowRight size={15} />
          </button>
        </div>

        {isLoading ? (
          <LoadingSkeleton count={3} />
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
            {gradeLessons.map((lesson) => (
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
      </section>

      {/* 7. Quick Practice + Gentle Encouragement Card (2-column on desktop) */}
      <section className="grid grid-cols-1 lg:grid-cols-2 gap-5 items-stretch">
        {quickPracticeLesson && (
          <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 flex flex-col justify-between gap-4">
            <div>
              <div className="w-11 h-11 rounded-2xl bg-[#22A99A]/15 text-[#22A99A] flex items-center justify-center mb-3">
                <BookOpenCheck size={22} />
              </div>
              <h2 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
                Luyện tập nhanh
              </h2>
              <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-1 leading-relaxed">
                Ôn lại kiến thức với vài câu hỏi ngắn từ bài “{quickPracticeLesson.title}”. Không tính giờ, sai được thử lại kèm gợi ý.
              </p>
            </div>
            <div>
              <PrimaryButton
                variant="secondary"
                gradeBand={gradeBand}
                onClick={() =>
                  pushRoute({ screen: 'exercise', lessonId: quickPracticeLesson.id })
                }
              >
                <span>Luyện tập</span>
                <ArrowRight size={18} />
              </PrimaryButton>
            </div>
          </div>
        )}

        {/* Gentle, non-pressuring encouragement card (less mascot-like for Grade 5-6) */}
        <div className="bg-[#FFF9EA] dark:bg-[#2A251A] border border-[#FFCB66]/45 dark:border-[#FFCB66]/25 rounded-3xl p-6 flex flex-col justify-between gap-4">
          <div>
            <div className="w-11 h-11 rounded-2xl bg-[#FFCB66]/40 text-[#9B6106] dark:text-[#FFCB66] flex items-center justify-center mb-3">
              <Sparkles size={22} />
            </div>
            <h2 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
              {isUpper
                ? 'Học đều đặn theo nhịp của riêng em'
                : isEarly
                ? 'Mỗi ngày học một chút thật vui'
                : 'Cứ học chậm rãi và chắc chắn nhé'}
            </h2>
            <p className="text-sm text-[#575E78] dark:text-[#D1C9B8] mt-1.5 leading-relaxed">
              {isUpper
                ? 'Đọc kỹ đề cương, tự kiểm tra bằng bài luyện tập và đánh dấu hoàn thành khi em đã thực sự nắm vững bài.'
                : 'Con không cần vội vàng hay thi đua điểm số. Xem xong bài nào, con cứ bấm lưu hoặc làm vài câu luyện tập cùng cô nhé.'}
            </p>
          </div>
          <div className="text-xs font-medium text-[#8C5A08] dark:text-[#F5BF53]">
            Nội dung mẫu minh họa cho lớp 1–6 · Không quảng cáo
          </div>
        </div>
      </section>
    </div>
  );
}
