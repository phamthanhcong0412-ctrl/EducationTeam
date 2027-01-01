import {
  ContentVisibility,
  Lesson,
  LessonProgress,
  OutlineFormat,
  PublicationStatus,
} from '../models/types';
import { OUTLINES } from './mockCatalog';

export interface LessonFilterCriteria {
  query?: string;
  gradeId?: number | null;
  subjectId?: string | null;
  teacherId?: string | null;
  contentTypes?: Array<'video' | 'outline' | 'exercise' | 'pdf'>;
}

/**
 * Enforces visibility & publication status access rules for students/guests.
 * Note: In production, the backend MUST enforce these same rules before returning payloads.
 */
export function isLessonAccessibleToStudent(
  lesson: Lesson,
  joinedGroupIds: string[]
): boolean {
  if (lesson.publicationStatus !== PublicationStatus.Published) {
    return false;
  }
  if (lesson.visibility === ContentVisibility.Public) {
    return true;
  }
  return lesson.allowedGroupIds.some((gid) => joinedGroupIds.includes(gid));
}

export function filterLessons(
  lessons: Lesson[],
  joinedGroupIds: string[],
  criteria: LessonFilterCriteria
): Lesson[] {
  const q = (criteria.query || '').trim().toLowerCase();

  return lessons.filter((lesson) => {
    if (!isLessonAccessibleToStudent(lesson, joinedGroupIds)) {
      return false;
    }
    if (criteria.gradeId && lesson.gradeId !== criteria.gradeId) {
      return false;
    }
    if (criteria.subjectId && lesson.subjectId !== criteria.subjectId) {
      return false;
    }
    if (criteria.teacherId && lesson.teacherId !== criteria.teacherId) {
      return false;
    }
    if (criteria.contentTypes && criteria.contentTypes.length > 0) {
      const outline = lesson.outlineId ? OUTLINES[lesson.outlineId] : undefined;
      const hasVideo = lesson.youtubeStatus !== 'none';
      const hasOutline = Boolean(outline && outline.format !== OutlineFormat.None);
      const hasExercise = Boolean(lesson.exerciseSetId);
      const hasPdf =
        outline?.format === OutlineFormat.PDF ||
        lesson.attachments.some((a) => a.mimeType === 'application/pdf');

      const matchesAll = criteria.contentTypes.every((ct) => {
        if (ct === 'video') return hasVideo;
        if (ct === 'outline') return hasOutline;
        if (ct === 'exercise') return hasExercise;
        if (ct === 'pdf') return hasPdf;
        return true;
      });
      if (!matchesAll) return false;
    }
    if (q) {
      const haystack = `${lesson.title} ${lesson.summary}`.toLowerCase();
      if (!haystack.includes(q)) return false;
    }
    return true;
  });
}

/**
 * Merges guest local progress with remote student account progress without losing data:
 * - isCompleted uses logical OR (never loses a completed lesson)
 * - videoProgress / videoPositionSeconds keeps the higher progress or newer timestamp
 * - bestExerciseScore keeps the highest achieved score
 */
export function mergeLessonProgressMaps(
  guestMap: Record<string, LessonProgress>,
  accountMap: Record<string, LessonProgress>
): Record<string, LessonProgress> {
  const merged: Record<string, LessonProgress> = { ...accountMap };

  for (const [lessonId, guestProg] of Object.entries(guestMap)) {
    const existing = merged[lessonId];
    if (!existing) {
      merged[lessonId] = { ...guestProg };
      continue;
    }

    const guestNewer = new Date(guestProg.updatedAt).getTime() >= new Date(existing.updatedAt).getTime();
    merged[lessonId] = {
      lessonId,
      isCompleted: existing.isCompleted || guestProg.isCompleted,
      videoProgress: Math.max(existing.videoProgress, guestProg.videoProgress),
      videoPositionSeconds: Math.max(existing.videoPositionSeconds, guestProg.videoPositionSeconds),
      updatedAt: guestNewer ? guestProg.updatedAt : existing.updatedAt,
      bestExerciseScore:
        existing.bestExerciseScore !== undefined || guestProg.bestExerciseScore !== undefined
          ? Math.max(existing.bestExerciseScore ?? 0, guestProg.bestExerciseScore ?? 0)
          : undefined,
      totalExercises: guestProg.totalExercises ?? existing.totalExercises,
    };
  }

  return merged;
}

export function getLessonStatus(
  progress?: LessonProgress
): 'not_started' | 'in_progress' | 'completed' {
  if (!progress) return 'not_started';
  if (progress.isCompleted) return 'completed';
  if (progress.videoProgress > 0 || (progress.bestExerciseScore ?? 0) > 0) {
    return 'in_progress';
  }
  return 'not_started';
}
