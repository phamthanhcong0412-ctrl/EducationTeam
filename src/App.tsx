import React from 'react';
import { Bookmark, Compass, Home, User } from 'lucide-react';
import { AppStateProvider, NavRoute, TabKey, useAppState } from './state/AppStateContext';
import { OnboardingScreen } from './features/OnboardingScreen';
import { HomeScreen } from './features/HomeScreen';
import { ExploreScreen } from './features/ExploreScreen';
import { LibraryScreen } from './features/LibraryScreen';
import { ProfileScreen } from './features/ProfileScreen';
import { TeacherProfileScreen } from './features/TeacherProfileScreen';
import { CourseDetailScreen } from './features/CourseDetailScreen';
import { LessonDetailScreen } from './features/LessonDetailScreen';
import { ExerciseScreen } from './features/ExerciseScreen';
import { JoinGroupScreen } from './features/JoinGroupScreen';
import { getInitials } from './components/StitchIllustrations';

const TABS: Array<{ key: TabKey; label: string; icon: React.ComponentType<{ size?: number; strokeWidth?: number }> }> = [
  { key: 'home', label: 'Trang chủ', icon: Home },
  { key: 'explore', label: 'Khám phá', icon: Compass },
  { key: 'library', label: 'Thư viện', icon: Bookmark },
  { key: 'profile', label: 'Cá nhân', icon: User },
];

function RouteRenderer({ tab, route }: { tab: TabKey; route: NavRoute }) {
  switch (route.screen) {
    case 'teacher':
      return <TeacherProfileScreen teacherId={route.teacherId} />;
    case 'course':
      return <CourseDetailScreen courseId={route.courseId} />;
    case 'lesson':
      return (
        <LessonDetailScreen
          lessonId={route.lessonId}
          initialSegment={route.initialSegment}
        />
      );
    case 'exercise':
      return <ExerciseScreen lessonId={route.lessonId} />;
    case 'joinGroup':
      return <JoinGroupScreen />;
    case 'root':
    default:
      if (tab === 'home') return <HomeScreen />;
      if (tab === 'explore') return <ExploreScreen />;
      if (tab === 'library') return <LibraryScreen />;
      return <ProfileScreen />;
  }
}

function AppShell() {
  const {
    state,
    activeTab,
    setActiveTab,
    navStacks,
    resetTabToRoot,
    completeOnboarding,
  } = useAppState();

  if (!state.hasCompletedOnboarding) {
    return (
      <OnboardingScreen
        initialGradeId={state.profile.gradeId}
        initialDisplayName={state.profile.displayName}
        initialAvatarId={state.profile.avatarId}
        initialFavorites={state.profile.favoriteSubjectIds}
        onComplete={(data) => completeOnboarding(data)}
      />
    );
  }

  const currentStack = navStacks[activeTab];
  const currentRoute = currentStack[currentStack.length - 1];
  const isFullBleedMobileHeader = currentRoute.screen === 'course' || currentRoute.screen === 'lesson';

  const handleTabPress = (tabKey: TabKey) => {
    if (tabKey === activeTab) {
      resetTabToRoot(tabKey);
    } else {
      setActiveTab(tabKey);
    }
  };

  return (
    <div className="min-h-screen bg-white dark:bg-[#141625] text-[#27293F] dark:text-[#F4F4F8] flex">
      {/* Desktop / iPad Sidebar aligned with Stitch #27293F ink + #F5B7B8 blush */}
      <aside className="hidden md:flex md:flex-col md:w-64 shrink-0 bg-white dark:bg-[#191C2E] border-r border-[#E6E6EB] dark:border-white/10 sticky top-0 h-screen p-5 justify-between">
        <div className="space-y-8">
          <div className="flex items-center gap-3 px-1">
            <div className="w-10 h-10 rounded-full bg-[#27293F] dark:bg-[#F5B7B8] text-white dark:text-[#27293F] flex items-center justify-center font-display font-extrabold text-base shrink-0">
              H
            </div>
            <div>
              <div className="font-display font-bold text-[1.06rem] text-[#27293F] dark:text-[#F4F4F8] leading-none">
                Học cùng cô
              </div>
              <div className="text-xs text-[#5A5D72] dark:text-[#A7ABBE] mt-1">
                Lớp {state.profile.gradeId} · Học sinh
              </div>
            </div>
          </div>

          <nav aria-label="Điều hướng chính" className="space-y-1">
            {TABS.map((tab) => {
              const active = tab.key === activeTab;
              const Icon = tab.icon;
              return (
                <button
                  key={tab.key}
                  type="button"
                  onClick={() => handleTabPress(tab.key)}
                  aria-current={active ? 'page' : undefined}
                  className={`w-full min-h-[46px] px-3.5 rounded-xl flex items-center gap-3 text-sm font-semibold transition-colors cursor-pointer whitespace-nowrap ${
                    active
                      ? 'bg-[#27293F] text-white dark:bg-[#F5B7B8] dark:text-[#27293F]'
                      : 'text-[#5A5D72] dark:text-[#A7ABBE] hover:bg-[#F2F2F4] dark:hover:bg-[#23263B] hover:text-[#27293F] dark:hover:text-white'
                  }`}
                >
                  <Icon size={19} strokeWidth={active ? 2.2 : 1.8} />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </nav>
        </div>

        {/* Quiet Student Row */}
        <button
          type="button"
          onClick={() => setActiveTab('profile')}
          className="p-2.5 rounded-xl bg-[#F2F2F4] dark:bg-[#23263B] flex items-center gap-3 text-left hover:bg-[#E8E8EC] dark:hover:bg-[#2E324C] transition-colors cursor-pointer"
        >
          <div className="w-9 h-9 rounded-full bg-[#F5B7B8] text-[#27293F] font-display font-bold text-xs flex items-center justify-center shrink-0">
            {getInitials(state.profile.displayName)}
          </div>
          <div className="min-w-0">
            <div className="font-semibold text-sm text-[#27293F] dark:text-[#F4F4F8] truncate">
              {state.profile.displayName}
            </div>
            <div className="text-xs text-[#5A5D72] dark:text-[#A7ABBE]">
              Lớp {state.profile.gradeId}
            </div>
          </div>
        </button>
      </aside>

      {/* Main Content Area */}
      <main className="flex-1 min-w-0">
        <div
          className={`max-w-3xl lg:max-w-4xl mx-auto ${
            isFullBleedMobileHeader
              ? 'px-0 sm:px-6 pt-0 sm:pt-6 pb-24 md:pb-10'
              : 'px-5 sm:px-6 pt-6 pb-24 md:pb-10'
          }`}
        >
          <RouteRenderer tab={activeTab} route={currentRoute} />
        </div>
      </main>

      {/* Mobile Fixed 4-Tab Bottom Bar matching Stitch */}
      <nav
        aria-label="Thanh điều hướng dưới cùng"
        className="md:hidden fixed bottom-0 left-0 right-0 z-40 bg-white dark:bg-[#1C1F33] border-t border-[#E6E6EB] dark:border-white/10 pb-safe"
      >
        <div className="grid grid-cols-4 h-16 items-center max-w-md mx-auto">
          {TABS.map((tab) => {
            const active = tab.key === activeTab;
            const Icon = tab.icon;
            return (
              <button
                key={tab.key}
                type="button"
                onClick={() => handleTabPress(tab.key)}
                aria-current={active ? 'page' : undefined}
                className={`min-h-[48px] flex flex-col items-center justify-center gap-1 cursor-pointer transition-colors ${
                  active
                    ? 'text-[#27293F] dark:text-[#F5B7B8]'
                    : 'text-[#5A5D72] dark:text-[#A7ABBE]'
                }`}
              >
                <Icon size={21} strokeWidth={active ? 2.2 : 1.8} />
                <span className={`text-[12px] leading-tight whitespace-nowrap ${active ? 'font-bold' : 'font-medium'}`}>
                  {tab.label}
                </span>
              </button>
            );
          })}
        </div>
      </nav>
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
