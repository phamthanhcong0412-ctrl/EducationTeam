import React, { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { LessonProgress, StudentProfile } from '../models/types';

/** Các màn hình duy nhất trong phiên bản tinh gọn 3 màn hình */
export type NavRoute =
  | { screen: 'home' }
  | { screen: 'course'; courseId: string }
  | { screen: 'lesson'; lessonId: string };

interface PersistedState {
  profile: StudentProfile;
  savedLessonIds: string[];
  progressMap: Record<string, LessonProgress>;
  downloadedAttachmentIds: string[];
}

const STORAGE_KEY = 'hoc_cung_co_stitch_v2';

/**
 * Dữ liệu mặc định khởi tạo khớp đúng ví dụ Stitch:
 * - Học sinh: Gia Bảo, Lớp 4
 * - Toán lớp 4: đã học bài 01 & 02, đang học bài 03
 */
const DEFAULT_STATE: PersistedState = {
  profile: {
    displayName: 'Gia Bảo',
    gradeId: 4,
  },
  savedLessonIds: [],
  progressMap: {
    'les-m4-1': {
      lessonId: 'les-m4-1',
      videoProgress: 1,
      isCompleted: true,
      updatedAt: '2027-01-01T08:00:00Z',
    },
    'les-m4-2': {
      lessonId: 'les-m4-2',
      videoProgress: 1,
      isCompleted: true,
      updatedAt: '2027-01-01T09:00:00Z',
    },
    'les-m4-3': {
      lessonId: 'les-m4-3',
      videoProgress: 0.45,
      isCompleted: false,
      updatedAt: '2027-01-01T10:00:00Z',
    },
  },
  downloadedAttachmentIds: [],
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
      progressMap: parsed.progressMap ?? DEFAULT_STATE.progressMap,
    };
  } catch {
    return DEFAULT_STATE;
  }
}

interface AppContextValue {
  state: PersistedState;
  currentRoute: NavRoute;
  pushRoute: (route: NavRoute) => void;
  popRoute: () => void;
  /** Đổi lớp học mà KHÔNG xóa bài đã lưu hay lịch sử tiến độ */
  setGrade: (gradeId: number) => void;
  /** Lưu hoặc bỏ lưu bài học */
  toggleSaveLesson: (lessonId: string) => void;
  /** Chỉ đánh dấu hoàn thành khi học sinh chủ động bấm nút */
  toggleLessonCompleted: (lessonId: string) => void;
  /** Ghi nhận tiến độ xem video (tách riêng khỏi hoàn thành) */
  recordVideoProgress: (lessonId: string, ratio: number) => void;
  /** Đánh dấu tệp PDF đã được tải đọc offline */
  markAttachmentDownloaded: (attachmentId: string) => void;
}

const AppStateContext = createContext<AppContextValue | null>(null);

export function AppStateProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<PersistedState>(loadInitialState);
  const [stack, setStack] = useState<NavRoute[]>([{ screen: 'home' }]);

  // Lưu trạng thái vào localStorage mỗi khi người dùng thay đổi
  useEffect(() => {
    try {
      window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch {
      // Bỏ qua lỗi quota nếu trình duyệt chặn localStorage
    }
  }, [state]);

  const pushRoute = useCallback((route: NavRoute) => {
    setStack((prev) => [...prev, route]);
    window.scrollTo({ top: 0 });
  }, []);

  const popRoute = useCallback(() => {
    setStack((prev) => (prev.length > 1 ? prev.slice(0, -1) : prev));
    window.scrollTo({ top: 0 });
  }, []);

  const setGrade = useCallback((gradeId: number) => {
    if (gradeId < 1 || gradeId > 6) return;
    setState((prev) => ({
      ...prev,
      profile: { ...prev.profile, gradeId },
    }));
  }, []);

  const toggleSaveLesson = useCallback((lessonId: string) => {
    setState((prev) => {
      const exists = prev.savedLessonIds.includes(lessonId);
      return {
        ...prev,
        savedLessonIds: exists
          ? prev.savedLessonIds.filter((id) => id !== lessonId)
          : [...prev.savedLessonIds, lessonId],
      };
    });
  }, []);

  const toggleLessonCompleted = useCallback((lessonId: string) => {
    setState((prev) => {
      const existing = prev.progressMap[lessonId];
      const nextCompleted = !existing?.isCompleted;
      return {
        ...prev,
        progressMap: {
          ...prev.progressMap,
          [lessonId]: {
            lessonId,
            videoProgress: existing?.videoProgress ?? 0,
            isCompleted: nextCompleted,
            updatedAt: new Date().toISOString(),
          },
        },
      };
    });
  }, []);

  const recordVideoProgress = useCallback((lessonId: string, ratio: number) => {
    setState((prev) => {
      const existing = prev.progressMap[lessonId];
      return {
        ...prev,
        progressMap: {
          ...prev.progressMap,
          [lessonId]: {
            lessonId,
            videoProgress: Math.max(existing?.videoProgress ?? 0, Math.min(1, ratio)),
            isCompleted: existing?.isCompleted ?? false,
            updatedAt: new Date().toISOString(),
          },
        },
      };
    });
  }, []);

  const markAttachmentDownloaded = useCallback((attachmentId: string) => {
    setState((prev) => {
      if (prev.downloadedAttachmentIds.includes(attachmentId)) return prev;
      return {
        ...prev,
        downloadedAttachmentIds: [...prev.downloadedAttachmentIds, attachmentId],
      };
    });
  }, []);

  const currentRoute = stack[stack.length - 1];

  return (
    <AppStateContext.Provider
      value={{
        state,
        currentRoute,
        pushRoute,
        popRoute,
        setGrade,
        toggleSaveLesson,
        toggleLessonCompleted,
        recordVideoProgress,
        markAttachmentDownloaded,
      }}
    >
      {children}
    </AppStateContext.Provider>
  );
}

export function useAppState(): AppContextValue {
  const ctx = useContext(AppStateContext);
  if (!ctx) throw new Error('useAppState phải được dùng bên trong AppStateProvider');
  return ctx;
}
