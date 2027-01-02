/**
 * Định nghĩa các kiểu dữ liệu cốt lõi cho ứng dụng "Học cùng cô" (3 màn hình chính).
 * Quan hệ dữ liệu: Teacher → Course → Chapter → Lesson.
 */

/** Trạng thái hiển thị công khai hoặc giới hạn theo nhóm học */
export enum ContentVisibility {
  Public = 'public',
  GroupOnly = 'groupOnly',
}

/** Trạng thái xuất bản bài học (bài nháp/đã lưu trữ sẽ ẩn với học sinh) */
export enum PublicationStatus {
  Draft = 'draft',
  Published = 'published',
  Archived = 'archived',
}

/** Định dạng đề cương bài học */
export enum OutlineFormat {
  Structured = 'structured',
  PDF = 'pdf',
  None = 'none',
}

/** Trạng thái video YouTube (không bao giờ giả tạo mã videoId) */
export type YouTubeStatus = 'embeddable' | 'unavailable' | 'not_linked' | 'none';

/** Trạng thái học tập hiển thị trên từng bài học */
export type LessonStatus = 'not_started' | 'in_progress' | 'completed';

/** Thông tin khối lớp (Lớp 1 đến Lớp 6) */
export interface Grade {
  id: number;
  label: string;
}

/** Thông tin môn học */
export interface Subject {
  id: string;
  name: string;
  shortName: string;
  gradeIds: number[];
}

/** Thông tin giáo viên */
export interface Teacher {
  id: string;
  name: string;
  bio: string;
  subjectIds: string[];
  gradeIds: number[];
}

/** Bộ bài giảng thuộc một môn và một khối lớp */
export interface Course {
  id: string;
  teacherId: string;
  subjectId: string;
  gradeId: number;
  title: string;
  description: string;
}

/** Chương học nằm trong một bộ bài giảng */
export interface Chapter {
  id: string;
  courseId: string;
  order: number;
  title: string;
}

/** Nội dung trang PDF minh họa cho trình đọc tài liệu */
export interface PDFPageContent {
  pageNumber: number;
  heading: string;
  paragraphs: string[];
  callout?: string;
}

/** File đính kèm của bài học (PDF hoặc tài liệu đọc) */
export interface Attachment {
  id: string;
  title: string;
  mimeType: string;
  fileSize: string;
  allowDownload: boolean;
  pages?: PDFPageContent[];
}

/** Một mục trong đề cương có cấu trúc */
export interface OutlineSection {
  heading: string;
  bullets: string[];
  example?: string;
}

/** Đề cương bài học (dạng cấu trúc native hoặc PDF) */
export interface Outline {
  id: string;
  title: string;
  format: OutlineFormat;
  sections?: OutlineSection[];
  pdfPages?: PDFPageContent[];
  fileSize?: string;
  allowDownload?: boolean;
}

/** Câu hỏi luyện tập trắc nghiệm đơn giản gắn với bài học */
export interface Exercise {
  id: string;
  question: string;
  options: string[];
  correctIndex: number;
  explanation: string;
}

/** Bài học chi tiết */
export interface Lesson {
  id: string;
  courseId: string;
  chapterId: string;
  teacherId: string;
  gradeId: number;
  subjectId: string;
  order: number;
  title: string;
  summary: string;
  /** Đoạn nội dung thứ 2 trình bày theo kiểu trang đọc */
  detailParagraph?: string;
  /** Ghi nhớ ngắn hiển thị ở khối gạch dọc */
  keyTakeaway?: string;
  durationLabel: string;
  youtubeVideoId?: string;
  youtubeStatus: YouTubeStatus;
  youtubeNote?: string;
  outlineId?: string;
  attachments: Attachment[];
  exercises: Exercise[];
  visibility: ContentVisibility;
  publicationStatus: PublicationStatus;
  allowedGroupIds: string[];
}

/** Tiến độ học tập của học sinh theo từng bài học */
export interface LessonProgress {
  lessonId: string;
  /** Tỉ lệ đã xem video (0..1) — tách riêng khỏi trạng thái đã hoàn thành */
  videoProgress: number;
  /** Chỉ chuyển sang true khi học sinh chủ động bấm "Đánh dấu đã học" */
  isCompleted: boolean;
  updatedAt: string;
}

/** Hồ sơ học sinh lưu cục bộ */
export interface StudentProfile {
  displayName: string;
  gradeId: number;
}
