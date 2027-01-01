export enum GradeBand {
  Early = 'EARLY',   // Lớp 1–2
  Middle = 'MIDDLE', // Lớp 3–4
  Upper = 'UPPER',   // Lớp 5–6
}

export enum ContentVisibility {
  Public = 'public',
  GroupOnly = 'groupOnly',
}

export enum PublicationStatus {
  Draft = 'draft',
  Published = 'published',
  Archived = 'archived',
}

export enum OutlineFormat {
  Structured = 'structured',
  PDF = 'pdf',
  Docx = 'docx',
  None = 'none',
}

export enum ExerciseType {
  MultipleChoice = 'multipleChoice',
  TrueFalse = 'trueFalse',
  Matching = 'matching',
}

export enum UserRole {
  Guest = 'guest',
  Student = 'student',
}

export enum NetworkSimulationMode {
  Normal = 'normal',
  Slow = 'slow',
  Offline = 'offline',
  Error = 'error',
}

export interface Grade {
  id: number; // 1..6
  label: string;
  band: GradeBand;
  subtitle: string;
}

export interface Subject {
  id: string;
  name: string;
  shortName: string;
  gradeIds: number[];
  iconName: 'calculator' | 'book' | 'globe' | 'leaf' | 'languages' | 'compass';
  accentColor: string;
}

export interface Teacher {
  id: string;
  name: string;
  title: string;
  avatarURL: string;
  bio: string;
  subjectIds: string[];
  gradeIds: number[];
  isPrimary: boolean;
}

export interface Course {
  id: string;
  teacherId: string;
  title: string;
  description: string;
  coverURL?: string;
  coverTheme: 'math' | 'vietnamese' | 'science' | 'english' | 'history';
  gradeId: number;
  subjectId: string;
  chapterIds: string[];
}

export interface Chapter {
  id: string;
  courseId: string;
  title: string;
  order: number;
  lessonIds: string[];
}

export interface Attachment {
  id: string;
  title: string;
  fileURL: string;
  mimeType: string;
  fileSize: string;
  allowDownload: boolean;
  isBrokenDemo?: boolean;
  pages?: PDFPageContent[];
}

export interface PDFPageContent {
  pageNumber: number;
  heading: string;
  paragraphs: string[];
  callout?: string;
}

export interface StructuredOutlineSection {
  heading: string;
  bullets: string[];
  example?: string;
}

export interface Outline {
  id: string;
  title: string;
  format: OutlineFormat;
  structuredContent?: StructuredOutlineSection[];
  fileURL?: string;
  pdfPages?: PDFPageContent[];
  fileSize?: string;
  allowDownload?: boolean;
}

export interface MatchingPair {
  id: string;
  left: string;
  right: string;
}

export interface Exercise {
  id: string;
  lessonId: string;
  type: ExerciseType;
  prompt: string;
  options?: string[];
  matchingPairs?: MatchingPair[];
  correctAnswer: string; // For multipleChoice/trueFalse: exact option string; for matching: 'matched'
  explanation: string;
  hint: string;
  order: number;
  topicTag: string;
}

export interface Lesson {
  id: string;
  courseId: string;
  chapterId: string;
  teacherId: string;
  gradeId: number;
  subjectId: string;
  title: string;
  summary: string;
  objectives: string[];
  thumbnailURL?: string;
  coverTheme: 'math' | 'vietnamese' | 'science' | 'english' | 'history';
  youtubeVideoId?: string;
  youtubeStatus: 'embeddable' | 'unavailable' | 'not_linked' | 'none';
  youtubeNote?: string;
  durationLabel?: string;
  outlineId?: string;
  attachments: Attachment[];
  exerciseSetId?: string;
  visibility: ContentVisibility;
  allowedGroupIds: string[];
  publicationStatus: PublicationStatus;
  publishedAt: string;
  order: number;
  audioGuideText?: string;
}

export interface LessonProgress {
  lessonId: string;
  videoPositionSeconds: number;
  videoProgress: number; // 0..1
  isCompleted: boolean;
  updatedAt: string;
  bestExerciseScore?: number;
  totalExercises?: number;
}

export interface StudentProfile {
  id: string;
  displayName: string;
  avatarId: string;
  gradeId: number;
  favoriteSubjectIds: string[];
  role: UserRole;
  accountEmail?: string;
}

export interface StudyGroup {
  id: string;
  inviteCode: string;
  teacherId: string;
  name: string;
  gradeId: number;
  description: string;
  isExpired?: boolean;
}

export interface AppSettings {
  theme: 'light' | 'dark';
  textScale: number; // 0.9, 1, 1.12, 1.25
  soundEnabled: boolean;
  reduceMotion: boolean;
  networkMode: NetworkSimulationMode;
}

export function getGradeBand(gradeId: number): GradeBand {
  if (gradeId <= 2) return GradeBand.Early;
  if (gradeId <= 4) return GradeBand.Middle;
  return GradeBand.Upper;
}
