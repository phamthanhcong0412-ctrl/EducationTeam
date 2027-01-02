import React from 'react';
import { AppStateProvider, useAppState } from './state/AppStateContext';
import { HomeScreen } from './features/HomeScreen';
import { CourseDetailScreen } from './features/CourseDetailScreen';
import { LessonDetailScreen } from './features/LessonDetailScreen';

/**
 * Điều phối hiển thị đúng 3 màn hình cốt lõi theo thiết kế Stitch:
 * 1. Trang chủ (HomeScreen)
 * 2. Bộ bài giảng (CourseDetailScreen)
 * 3. Chi tiết bài học (LessonDetailScreen)
 * Không có màn onboarding chắn ngang hay các tab thừa chưa triển khai.
 */
function AppShell() {
  const { currentRoute } = useAppState();
  const isFullBleedTop = currentRoute.screen === 'course' || currentRoute.screen === 'lesson';

  return (
    <div className="min-h-screen bg-[#F2F2F4]/60 dark:bg-[#0F111D] text-[#27293F] dark:text-[#F4F4F8] flex justify-center">
      {/* Khung mobile gọn gàng theo đúng tỷ lệ thiết kế Stitch (rộng tối đa 448px trên desktop) */}
      <main
        className={`w-full max-w-md min-h-screen bg-white dark:bg-[#141625] sm:border-x sm:border-[#E6E6EB] dark:sm:border-white/10 ${
          isFullBleedTop ? 'p-0' : 'px-5 pt-6 pb-8'
        }`}
      >
        {currentRoute.screen === 'course' && (
          <CourseDetailScreen courseId={currentRoute.courseId} />
        )}
        {currentRoute.screen === 'lesson' && (
          <LessonDetailScreen lessonId={currentRoute.lessonId} />
        )}
        {currentRoute.screen === 'home' && <HomeScreen />}
      </main>
    </div>
  );
}

export default function App() {
  return (
    <AppStateProvider>
      <AppShell />
    </AppStateProvider>
  );
}
