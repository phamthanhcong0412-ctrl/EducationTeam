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
import { StudentAvatar } from './components/StudentAvatar';

const TABS: Array<{ key: TabKey; label: string; icon: React.ComponentType<{ size?: number }> }> = [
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

  const handleTabPress = (tabKey: TabKey) => {
    if (tabKey === activeTab) {
      // iOS native behavior: tapping active tab pops to root of that tab
      resetTabToRoot(tabKey);
    } else {
      // Preserves independent navigation stack per tab
      setActiveTab(tabKey);
    }
  };

  return (
    <div className="min-h-screen bg-[#F7F8FC] dark:bg-[#111524] text-[#202640] dark:text-[#F3F5FD] flex">
      {/* iPad / Desktop Adaptive Sidebar (matches iPadOS TabView / Split Navigation) */}
      <aside className="hidden md:flex md:flex-col md:w-64 lg:w-72 shrink-0 bg-white dark:bg-[#1A2035] border-r border-[#202640]/8 dark:border-white/10 sticky top-0 h-screen p-5 justify-between">
        <div className="space-y-8">
          <div className="flex items-center gap-3 px-2">
            <div className="w-10 h-10 rounded-2xl bg-[#4F63E6] text-white flex items-center justify-center font-display font-extrabold text-lg">
              H
            </div>
            <div>
              <div className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD] leading-none">
                Học cùng cô
              </div>
              <div className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-1">
                Lớp {state.profile.gradeId} · Học sinh
              </div>
            </div>
          </div>

          <nav aria-label="Điều hướng chính" className="space-y-1.5">
            {TABS.map((tab) => {
              const active = tab.key === activeTab;
              const Icon = tab.icon;
              return (
                <button
                  key={tab.key}
                  type="button"
                  onClick={() => handleTabPress(tab.key)}
                  aria-current={active ? 'page' : undefined}
                  className={`w-full min-h-[48px] px-4 rounded-2xl flex items-center gap-3.5 text-sm font-semibold transition-all cursor-pointer whitespace-nowrap ${
                    active
                      ? 'bg-[#4F63E6] text-white shadow-sm shadow-[#4F63E6]/25'
                      : 'text-[#687089] dark:text-[#A5AEC8] hover:bg-[#F7F8FC] dark:hover:bg-[#232A45] hover:text-[#202640] dark:hover:text-white'
                  }`}
                >
                  <Icon size={20} />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </nav>
        </div>

        {/* Quiet Student Card at bottom of sidebar */}
        <button
          type="button"
          onClick={() => setActiveTab('profile')}
          className="p-3 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45] flex items-center gap-3 text-left hover:opacity-90 transition-opacity cursor-pointer"
        >
          <StudentAvatar avatarId={state.profile.avatarId} size={40} />
          <div className="min-w-0">
            <div className="font-semibold text-sm text-[#202640] dark:text-[#F3F5FD] truncate">
              {state.profile.displayName}
            </div>
            <div className="text-xs text-[#687089] dark:text-[#A5AEC8]">
              Khối Lớp {state.profile.gradeId}
            </div>
          </div>
        </button>
      </aside>

      {/* Main Content Area (generous desktop width + mobile thumb-safe bottom spacing) */}
      <main className="flex-1 min-w-0">
        <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 pt-5 sm:pt-7 pb-24 md:pb-10">
          <RouteRenderer tab={activeTab} route={currentRoute} />
        </div>
      </main>

      {/* Mobile Fixed 4-Tab Bottom Navigation Bar (under 15% mobile sticky cap) */}
      <nav
        aria-label="Thanh điều hướng dưới cùng"
        className="md:hidden fixed bottom-0 left-0 right-0 z-40 bg-white/92 dark:bg-[#1A2035]/92 backdrop-blur-md border-t border-[#202640]/8 dark:border-white/10 pb-safe"
      >
        <div className="grid grid-cols-4 h-16 items-center">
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
                    ? 'text-[#4F63E6] dark:text-[#8190F7]'
                    : 'text-[#687089] dark:text-[#A5AEC8]'
                }`}
              >
                <Icon size={22} />
                <span className="text-[11px] font-semibold tracking-tight whitespace-nowrap">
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
