import React, { createContext, useContext, useEffect, useState, useCallback } from 'react';
import {
  AppSettings,
  LessonProgress,
  NetworkSimulationMode,
  StudentProfile,
  UserRole,
} from '../models/types';
import { mergeLessonProgressMaps } from '../data/domainLogic';

export type TabKey = 'home' | 'explore' | 'library' | 'profile';

export type NavRoute =
  | { screen: 'root' }
  | { screen: 'teacher'; teacherId: string }
  | { screen: 'course'; courseId: string }
  | { screen: 'lesson'; lessonId: string; initialSegment?: 'content' | 'outline' | 'exercise' }
  | { screen: 'exercise'; lessonId: string }
  | { screen: 'joinGroup' };

interface PersistedState {
  hasCompletedOnboarding: boolean;
  profile: StudentProfile;
  savedLessonIds: string[];
  followedTeacherIds: string[];
  joinedGroupIds: string[];
  progressMap: Record<string, LessonProgress>;
  downloadedAttachmentIds: string[];
  settings: AppSettings;
}

const STORAGE_KEY = 'education_app_state_v1';

const DEFAULT_STATE: PersistedState = {
  hasCompletedOnboarding: false,
  profile: {
    id: 'guest-local',
    displayName: 'Minh An',
    avatarId: 'owl',
    gradeId: 3,
    favoriteSubjectIds: ['math', 'vietnamese'],
    role: UserRole.Guest,
  },
  savedLessonIds: ['lesson-g3-math-1'],
  followedTeacherIds: ['teacher-primary'],
  joinedGroupIds: [],
  progressMap: {},
  downloadedAttachmentIds: [],
  settings: {
    theme: 'light',
    textScale: 1,
    soundEnabled: true,
    reduceMotion: false,
    networkMode: NetworkSimulationMode.Normal,
  },
};

function loadInitialState(): PersistedState {
  if (typeof window === 'undefined') return DEFAULT_STATE;
  try {
    const raw = window.localStorage.getItem(STORAGE_KEY);
    if (!raw) return DEFAULT_STATE;
    const parsed = JSON.parse(raw) as Partial<PersistedState>;
    return {
      ...DEFAULT_STATE,
      ...parsed,
      profile: { ...DEFAULT_STATE.profile, ...(parsed.profile || {}) },
      settings: { ...DEFAULT_STATE.settings, ...(parsed.settings || {}) },
    };
  } catch {
    return DEFAULT_STATE;
  }
}

interface AppContextValue {
  state: PersistedState;
  activeTab: TabKey;
  setActiveTab: (tab: TabKey) => void;
  navStacks: Record<TabKey, NavRoute[]>;
  pushRoute: (route: NavRoute, targetTab?: TabKey) => void;
  popRoute: () => void;
  resetTabToRoot: (tab: TabKey) => void;
  explorePreset: {
    query?: string;
    subjectId?: string | null;
    gradeId?: number | null;
    teacherId?: string | null;
    segment?: 'lessons' | 'teachers';
  } | null;
  openExploreWithFilter: (preset: {
    query?: string;
    subjectId?: string | null;
    gradeId?: number | null;
    teacherId?: string | null;
    segment?: 'lessons' | 'teachers';
  }) => void;
  clearExplorePreset: () => void;
  completeOnboarding: (updates: Partial<StudentProfile>) => void;
  reopenOnboarding: () => void;
  setGrade: (gradeId: number) => void;
  updateProfile: (updates: Partial<StudentProfile>) => void;
  toggleSaveLesson: (lessonId: string) => void;
  toggleFollowTeacher: (teacherId: string) => void;
  joinGroup: (groupId: string) => void;
  leaveGroup: (groupId: string) => void;
  updateVideoProgress: (lessonId: string, seconds: number, ratio: number) => void;
  toggleLessonCompleted: (lessonId: string, completed?: boolean) => void;
  recordExerciseResult: (lessonId: string, score: number, total: number) => void;
  toggleDownloadedAttachment: (attachmentId: string, downloaded: boolean) => void;
  updateSettings: (updates: Partial<AppSettings>) => void;
  signInDemoStudent: (email: string) => { mergedCount: number };
  signOutToGuest: () => void;
  addArchivedLessonDemoToSaved: () => void;
  resetAllLocalData: () => void;
}

const AppStateContext = createContext<AppContextValue | null>(null);

export function AppStateProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<PersistedState>(loadInitialState);
  const [activeTab, setActiveTabState] = useState<TabKey>('home');
  const [navStacks, setNavStacks] = useState<Record<TabKey, NavRoute[]>>({
    home: [{ screen: 'root' }],
    explore: [{ screen: 'root' }],
    library: [{ screen: 'root' }],
    profile: [{ screen: 'root' }],
  });
  const [explorePreset, setExplorePreset] = useState<AppContextValue['explorePreset']>(null);

  // Sync to localStorage
  useEffect(() => {
    try {
      window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch {
      // Ignore storage quota errors in sandbox
    }
  }, [state]);

  // Apply Theme, Text Scale & Reduce Motion to root html element
  useEffect(() => {
    const html = document.documentElement;
    if (state.settings.theme === 'dark') {
      html.classList.add('dark');
    } else {
      html.classList.remove('dark');
    }
    html.style.setProperty('--text-scale', String(state.settings.textScale));
    if (state.settings.reduceMotion) {
      html.classList.add('reduce-motion');
    } else {
      html.classList.remove('reduce-motion');
    }
  }, [state.settings.theme, state.settings.textScale, state.settings.reduceMotion]);

  const setActiveTab = useCallback((tab: TabKey) => {
    setActiveTabState(tab);
  }, []);

  const pushRoute = useCallback(
    (route: NavRoute, targetTab?: TabKey) => {
      const tab = targetTab || activeTab;
      if (targetTab && targetTab !== activeTab) {
        setActiveTabState(targetTab);
      }
      setNavStacks((prev) => ({
        ...prev,
        [tab]: [...prev[tab], route],
      }));
      window.scrollTo({ top: 0, behavior: state.settings.reduceMotion ? 'auto' : 'smooth' });
    },
    [activeTab, state.settings.reduceMotion]
  );

  const popRoute = useCallback(() => {
    setNavStacks((prev) => {
      const stack = prev[activeTab];
      if (stack.length <= 1) return prev;
      return {
        ...prev,
        [activeTab]: stack.slice(0, -1),
      };
    });
  }, [activeTab]);

  const resetTabToRoot = useCallback((tab: TabKey) => {
    setNavStacks((prev) => ({
      ...prev,
      [tab]: [{ screen: 'root' }],
    }));
  }, []);

  const openExploreWithFilter = useCallback(
    (preset: NonNullable<AppContextValue['explorePreset']>) => {
      setExplorePreset(preset);
      setNavStacks((prev) => ({
        ...prev,
        explore: [{ screen: 'root' }],
      }));
      setActiveTabState('explore');
    },
    []
  );

  const clearExplorePreset = useCallback(() => setExplorePreset(null), []);

  const completeOnboarding = useCallback((updates: Partial<StudentProfile>) => {
    setState((prev) => ({
      ...prev,
      hasCompletedOnboarding: true,
      profile: {
        ...prev.profile,
        ...updates,
      },
    }));
  }, []);

  const reopenOnboarding = useCallback(() => {
    setState((prev) => ({ ...prev, hasCompletedOnboarding: false }));
  }, []);

  const setGrade = useCallback((gradeId: number) => {
    // Switching grade NEVER deletes saved lessons or progress history
    setState((prev) => ({
      ...prev,
      profile: { ...prev.profile, gradeId },
    }));
  }, []);

  const updateProfile = useCallback((updates: Partial<StudentProfile>) => {
    setState((prev) => ({
      ...prev,
      profile: { ...prev.profile, ...updates },
    }));
  }, []);

  const toggleSaveLesson = useCallback((lessonId: string) => {
    setState((prev) => {
      const exists = prev.savedLessonIds.includes(lessonId);
      return {
        ...prev,
        savedLessonIds: exists
          ? prev.savedLessonIds.filter((id) => id !== lessonId)
          : [lessonId, ...prev.savedLessonIds],
      };
    });
  }, []);

  const toggleFollowTeacher = useCallback((teacherId: string) => {
    setState((prev) => {
      const exists = prev.followedTeacherIds.includes(teacherId);
      return {
        ...prev,
        followedTeacherIds: exists
          ? prev.followedTeacherIds.filter((id) => id !== teacherId)
          : [...prev.followedTeacherIds, teacherId],
      };
    });
  }, []);

  const joinGroup = useCallback((groupId: string) => {
    setState((prev) => {
      if (prev.joinedGroupIds.includes(groupId)) return prev;
      return {
        ...prev,
        joinedGroupIds: [...prev.joinedGroupIds, groupId],
      };
    });
  }, []);

  const leaveGroup = useCallback((groupId: string) => {
    setState((prev) => ({
      ...prev,
      joinedGroupIds: prev.joinedGroupIds.filter((id) => id !== groupId),
    }));
  }, []);

  const updateVideoProgress = useCallback((lessonId: string, seconds: number, ratio: number) => {
    setState((prev) => {
      const existing = prev.progressMap[lessonId];
      // Video progress is strictly separate from isCompleted!
      return {
        ...prev,
        progressMap: {
          ...prev.progressMap,
          [lessonId]: {
            lessonId,
            videoPositionSeconds: Math.max(seconds, existing?.videoPositionSeconds ?? 0),
            videoProgress: Math.min(1, Math.max(ratio, existing?.videoProgress ?? 0)),
            isCompleted: existing?.isCompleted ?? false,
            updatedAt: new Date().toISOString(),
            bestExerciseScore: existing?.bestExerciseScore,
            totalExercises: existing?.totalExercises,
          },
        },
      };
    });
  }, []);

  const toggleLessonCompleted = useCallback((lessonId: string, completed?: boolean) => {
    setState((prev) => {
      const existing = prev.progressMap[lessonId];
      const nextCompleted = completed !== undefined ? completed : !(existing?.isCompleted ?? false);
      return {
        ...prev,
        progressMap: {
          ...prev.progressMap,
          [lessonId]: {
            lessonId,
            videoPositionSeconds: existing?.videoPositionSeconds ?? 0,
            videoProgress: existing?.videoProgress ?? 0,
            isCompleted: nextCompleted,
            updatedAt: new Date().toISOString(),
            bestExerciseScore: existing?.bestExerciseScore,
            totalExercises: existing?.totalExercises,
          },
        },
      };
    });
  }, []);

  const recordExerciseResult = useCallback((lessonId: string, score: number, total: number) => {
    setState((prev) => {
      const existing = prev.progressMap[lessonId];
      return {
        ...prev,
        progressMap: {
          ...prev.progressMap,
          [lessonId]: {
            lessonId,
            videoPositionSeconds: existing?.videoPositionSeconds ?? 0,
            videoProgress: existing?.videoProgress ?? 0,
            isCompleted: existing?.isCompleted ?? false,
            updatedAt: new Date().toISOString(),
            bestExerciseScore: Math.max(score, existing?.bestExerciseScore ?? 0),
            totalExercises: total,
          },
        },
      };
    });
  }, []);

  const toggleDownloadedAttachment = useCallback((attachmentId: string, downloaded: boolean) => {
    setState((prev) => {
      const has = prev.downloadedAttachmentIds.includes(attachmentId);
      if (downloaded && !has) {
        return {
          ...prev,
          downloadedAttachmentIds: [...prev.downloadedAttachmentIds, attachmentId],
        };
      }
      if (!downloaded && has) {
        return {
          ...prev,
          downloadedAttachmentIds: prev.downloadedAttachmentIds.filter((id) => id !== attachmentId),
        };
      }
      return prev;
    });
  }, []);

  const updateSettings = useCallback((updates: Partial<AppSettings>) => {
    setState((prev) => ({
      ...prev,
      settings: { ...prev.settings, ...updates },
    }));
  }, []);

  const signInDemoStudent = useCallback(
    (email: string) => {
      // Simulate existing cloud progress record to verify non-destructive merge strategy
      const simulatedCloudProgress: Record<string, LessonProgress> = {
        'lesson-g3-math-2': {
          lessonId: 'lesson-g3-math-2',
          videoPositionSeconds: 180,
          videoProgress: 0.45,
          isCompleted: false,
          updatedAt: '2026-09-21T08:00:00.000Z',
        },
      };
      let mergedCount = 0;
      setState((prev) => {
        const merged = mergeLessonProgressMaps(prev.progressMap, simulatedCloudProgress);
        mergedCount = Object.keys(merged).length;
        return {
          ...prev,
          progressMap: merged,
          profile: {
            ...prev.profile,
            id: 'student-demo-01',
            role: UserRole.Student,
            accountEmail: email.trim() || 'student.demo@education-app.example.com',
          },
        };
      });
      return { mergedCount };
    },
    []
  );

  const signOutToGuest = useCallback(() => {
    setState((prev) => ({
      ...prev,
      profile: {
        ...prev.profile,
        id: 'guest-local',
        role: UserRole.Guest,
        accountEmail: undefined,
      },
    }));
  }, []);

  const addArchivedLessonDemoToSaved = useCallback(() => {
    setState((prev) => {
      if (prev.savedLessonIds.includes('lesson-g3-archived-removed')) return prev;
      return {
        ...prev,
        savedLessonIds: ['lesson-g3-archived-removed', ...prev.savedLessonIds],
      };
    });
  }, []);

  const resetAllLocalData = useCallback(() => {
    window.localStorage.removeItem(STORAGE_KEY);
    setState({ ...DEFAULT_STATE, hasCompletedOnboarding: true });
    setNavStacks({
      home: [{ screen: 'root' }],
      explore: [{ screen: 'root' }],
      library: [{ screen: 'root' }],
      profile: [{ screen: 'root' }],
    });
  }, []);

  return (
    <AppStateContext.Provider
      value={{
        state,
        activeTab,
        setActiveTab,
        navStacks,
        pushRoute,
        popRoute,
        resetTabToRoot,
        explorePreset,
        openExploreWithFilter,
        clearExplorePreset,
        completeOnboarding,
        reopenOnboarding,
        setGrade,
        updateProfile,
        toggleSaveLesson,
        toggleFollowTeacher,
        joinGroup,
        leaveGroup,
        updateVideoProgress,
        toggleLessonCompleted,
        recordExerciseResult,
        toggleDownloadedAttachment,
        updateSettings,
        signInDemoStudent,
        signOutToGuest,
        addArchivedLessonDemoToSaved,
        resetAllLocalData,
      }}
    >
      {children}
    </AppStateContext.Provider>
  );
}

export function useAppState(): AppContextValue {
  const ctx = useContext(AppStateContext);
  if (!ctx) throw new Error('useAppState must be used within AppStateProvider');
  return ctx;
}
