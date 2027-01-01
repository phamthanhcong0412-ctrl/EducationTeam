import React, { useState } from 'react';
import {
  AlertCircle,
  Bookmark,
  BookOpen,
  Calculator,
  CheckCircle2,
  Compass,
  Download,
  FileText,
  Globe,
  Languages,
  Leaf,
  Lock,
  PlayCircle,
  RefreshCw,
  Volume2,
  WifiOff,
  X,
} from 'lucide-react';
import {
  Attachment,
  ContentVisibility,
  GradeBand,
  Lesson,
  LessonProgress,
  OutlineFormat,
  Subject,
  Teacher,
} from '../models/types';
import { GRADES, OUTLINES, SUBJECTS, TEACHERS } from '../data/mockCatalog';
import { getLessonStatus } from '../data/domainLogic';

/* 1. PrimaryButton — adapts touch height to 56-64px for Grades 1-2 */
interface PrimaryButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'primary' | 'secondary' | 'outline' | 'ghost';
  gradeBand?: GradeBand;
  fullWidth?: boolean;
}

export function PrimaryButton({
  variant = 'primary',
  gradeBand = GradeBand.Middle,
  fullWidth = false,
  className = '',
  children,
  ...rest
}: PrimaryButtonProps) {
  const heightClass =
    gradeBand === GradeBand.Early
      ? 'min-h-[56px] px-6 text-[1.06rem] rounded-2xl'
      : 'min-h-[46px] px-5 text-[0.95rem] rounded-2xl';

  const variantClasses = {
    primary:
      'bg-[#4F63E6] hover:bg-[#3F52D6] active:scale-[0.985] text-white shadow-sm shadow-[#4F63E6]/20',
    secondary:
      'bg-[#22A99A] hover:bg-[#1B9083] active:scale-[0.985] text-white shadow-sm shadow-[#22A99A]/20',
    outline:
      'bg-white dark:bg-[#1A2035] border border-[#202640]/12 dark:border-white/15 text-[#202640] dark:text-[#F3F5FD] hover:bg-[#EFF2FA] dark:hover:bg-[#232A45]',
    ghost:
      'bg-transparent text-[#4F63E6] dark:text-[#8190F7] hover:bg-[#4F63E6]/10',
  }[variant];

  return (
    <button
      type="button"
      className={`inline-flex items-center justify-center gap-2 font-semibold whitespace-nowrap shrink-0 transition-all duration-150 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#4F63E6] focus-visible:ring-offset-2 dark:focus-visible:ring-offset-[#111524] disabled:opacity-50 disabled:cursor-not-allowed cursor-pointer ${heightClass} ${variantClasses} ${
        fullWidth ? 'w-full' : ''
      } ${className}`}
      {...rest}
    >
      {children}
    </button>
  );
}

/* 2. GradeSelector — interactive Grade 1-6 horizontal bar or grid */
interface GradeSelectorProps {
  selectedGradeId: number;
  onSelect: (gradeId: number) => void;
  compact?: boolean;
}

export function GradeSelector({ selectedGradeId, onSelect, compact = false }: GradeSelectorProps) {
  return (
    <div
      role="radiogroup"
      aria-label="Chọn khối lớp từ lớp 1 đến lớp 6"
      className={`flex items-center gap-2 overflow-x-auto pb-1 ${compact ? '' : 'flex-wrap'}`}
    >
      {GRADES.map((g) => {
        const active = g.id === selectedGradeId;
        return (
          <button
            key={g.id}
            type="button"
            role="radio"
            aria-checked={active}
            onClick={() => onSelect(g.id)}
            className={`min-h-[44px] px-4 rounded-2xl font-semibold text-sm whitespace-nowrap shrink-0 transition-all duration-150 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#4F63E6] ${
              active
                ? 'bg-[#4F63E6] text-white shadow-sm'
                : 'bg-white dark:bg-[#1A2035] text-[#202640] dark:text-[#F3F5FD] border border-[#202640]/10 dark:border-white/10 hover:border-[#4F63E6]/50'
            }`}
          >
            {g.label}
          </button>
        );
      })}
    </div>
  );
}

/* Helper: Subject Icon */
export function SubjectIcon({ name, size = 22 }: { name: Subject['iconName']; size?: number }) {
  switch (name) {
    case 'calculator':
      return <Calculator size={size} />;
    case 'book':
      return <BookOpen size={size} />;
    case 'languages':
      return <Languages size={size} />;
    case 'leaf':
      return <Leaf size={size} />;
    case 'compass':
      return <Compass size={size} />;
    default:
      return <Globe size={size} />;
  }
}

/* 3. SubjectCard */
interface SubjectCardProps {
  subject: Subject;
  lessonCount: number;
  gradeBand: GradeBand;
  onClick: () => void;
}

export function SubjectCard({ subject, lessonCount, gradeBand, onClick }: SubjectCardProps) {
  const isEarly = gradeBand === GradeBand.Early;
  return (
    <button
      type="button"
      onClick={onClick}
      className={`group text-left bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl transition-all duration-150 hover:border-[#4F63E6]/40 hover:-translate-y-0.5 active:scale-[0.99] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#4F63E6] cursor-pointer ${
        isEarly ? 'p-5 min-h-[124px]' : 'p-4 min-h-[104px]'
      } flex flex-col justify-between gap-3`}
    >
      <div
        className="w-11 h-11 rounded-2xl flex items-center justify-center text-white shrink-0"
        style={{ backgroundColor: subject.accentColor }}
      >
        <SubjectIcon name={subject.iconName} size={isEarly ? 24 : 21} />
      </div>
      <div>
        <div
          className={`font-display font-bold text-[#202640] dark:text-[#F3F5FD] leading-snug ${
            isEarly ? 'text-lg' : 'text-base'
          }`}
        >
          {subject.name}
        </div>
        <div className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-0.5 tabular-nums">
          {lessonCount} bài học
        </div>
      </div>
    </button>
  );
}

/* Resilient Image with Zero-Broken-Image fallback */
export function CoverArtwork({
  src,
  alt,
  theme,
  className = '',
}: {
  src?: string;
  alt: string;
  theme: 'math' | 'vietnamese' | 'science' | 'english' | 'history';
  className?: string;
}) {
  const [failed, setFailed] = useState(false);

  const palette = {
    math: 'from-[#E8ECFF] to-[#D8E2FF] dark:from-[#26305A] dark:to-[#1E2547] text-[#4F63E6] dark:text-[#96A4FA]',
    vietnamese: 'from-[#E2F6F3] to-[#CCEFE9] dark:from-[#1B3D3A] dark:to-[#172F2E] text-[#22A99A] dark:text-[#56D4C6]',
    science: 'from-[#E4F4EE] to-[#D2ECE2] dark:from-[#1D3B32] dark:to-[#162C26] text-[#2A9D8F] dark:text-[#5AD2C3]',
    english: 'from-[#FFF1E6] to-[#FFE2CC] dark:from-[#432B24] dark:to-[#32201C] text-[#D96B4F] dark:text-[#F59B82]',
    history: 'from-[#FFF5DC] to-[#FDE8B4] dark:from-[#41351D] dark:to-[#302716] text-[#C27D1A] dark:text-[#FFCB66]',
  }[theme];

  if (src && !failed) {
    return (
      <img
        src={src}
        alt={alt}
        referrerPolicy="no-referrer"
        onError={() => setFailed(true)}
        className={`w-full h-full object-cover ${className}`}
      />
    );
  }

  return (
    <div
      className={`w-full h-full bg-gradient-to-br ${palette} flex flex-col items-center justify-center p-4 select-none ${className}`}
      role="img"
      aria-label={alt}
    >
      <svg width="56" height="56" viewBox="0 0 56 56" fill="none" aria-hidden="true">
        <rect x="8" y="10" width="40" height="36" rx="10" fill="currentColor" fillOpacity="0.16" />
        <circle cx="22" cy="24" r="6" fill="currentColor" fillOpacity="0.45" />
        <path d="M16 38L25 28L33 35L39 29L43 38H16Z" fill="currentColor" fillOpacity="0.6" />
      </svg>
    </div>
  );
}

/* 4. TeacherCard */
interface TeacherCardProps {
  teacher: Teacher;
  isFollowed: boolean;
  onToggleFollow: () => void;
  onOpenProfile: () => void;
  featured?: boolean;
}

export function TeacherCard({
  teacher,
  isFollowed,
  onToggleFollow,
  onOpenProfile,
  featured = false,
}: TeacherCardProps) {
  const [imgError, setImgError] = useState(false);
  const subjectNames = teacher.subjectIds
    .map((id) => SUBJECTS.find((s) => s.id === id)?.shortName)
    .filter(Boolean)
    .join(', ');
  const minG = Math.min(...teacher.gradeIds);
  const maxG = Math.max(...teacher.gradeIds);

  return (
    <div
      className={`bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-5 flex flex-col sm:flex-row sm:items-center gap-4 justify-between ${
        featured ? 'shadow-sm' : ''
      }`}
    >
      <div className="flex items-start sm:items-center gap-4 min-w-0">
        <button
          type="button"
          onClick={onOpenProfile}
          className="w-16 h-16 sm:w-[72px] sm:h-[72px] rounded-2xl overflow-hidden shrink-0 bg-[#EFF2FA] dark:bg-[#232A45] cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#4F63E6]"
          aria-label={`Xem hồ sơ ${teacher.name}`}
        >
          {!imgError ? (
            <img
              src={teacher.avatarURL}
              alt={teacher.name}
              referrerPolicy="no-referrer"
              onError={() => setImgError(true)}
              className="w-full h-full object-cover"
            />
          ) : (
            <div className="w-full h-full flex items-center justify-center font-display font-bold text-xl text-[#4F63E6]">
              {teacher.name.slice(0, 1)}
            </div>
          )}
        </button>

        <div className="min-w-0 flex-1">
          <div className="text-xs font-medium text-[#4F63E6] dark:text-[#8190F7]">
            {teacher.isPrimary ? 'Giáo viên chính' : 'Giáo viên minh họa'}
          </div>
          <button
            type="button"
            onClick={onOpenProfile}
            className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD] hover:text-[#4F63E6] dark:hover:text-[#8190F7] transition-colors text-left cursor-pointer truncate block max-w-full"
          >
            {teacher.name}
          </button>
          <div className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-0.5 flex flex-wrap items-center gap-x-1.5">
            <span>{subjectNames}</span>
            <span aria-hidden="true">·</span>
            <span>
              Lớp {minG}–{maxG}
            </span>
          </div>
          {!featured && (
            <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-1.5 line-clamp-2 leading-relaxed">
              {teacher.bio}
            </p>
          )}
        </div>
      </div>

      <div className="flex items-center gap-2 shrink-0 sm:flex-col sm:items-end lg:flex-row">
        <button
          type="button"
          onClick={onOpenProfile}
          className="min-h-[44px] px-4 rounded-2xl text-sm font-semibold text-[#202640] dark:text-[#F3F5FD] bg-[#EFF2FA] dark:bg-[#232A45] hover:bg-[#E2E7F7] dark:hover:bg-[#2D3659] transition-colors whitespace-nowrap shrink-0 cursor-pointer"
        >
          Xem hồ sơ
        </button>
        <button
          type="button"
          onClick={onToggleFollow}
          aria-pressed={isFollowed}
          className={`min-h-[44px] px-4 rounded-2xl text-sm font-semibold transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
            isFollowed
              ? 'bg-[#22A99A]/15 text-[#177A6F] dark:text-[#4AD6C6] hover:bg-[#22A99A]/25'
              : 'bg-[#4F63E6] text-white hover:bg-[#3F52D6]'
          }`}
        >
          {isFollowed ? 'Đang theo dõi' : 'Theo dõi'}
        </button>
      </div>
    </div>
  );
}

/* 5. ProgressIndicator */
export function ProgressIndicator({
  value,
  label,
  completed = false,
}: {
  value: number; // 0..1
  label?: string;
  completed?: boolean;
}) {
  const pct = Math.round(Math.min(1, Math.max(0, value)) * 100);
  return (
    <div className="w-full">
      {label && (
        <div className="flex items-center justify-between text-xs text-[#687089] dark:text-[#A5AEC8] mb-1.5">
          <span>{label}</span>
          <span className="font-semibold tabular-nums text-[#202640] dark:text-[#F3F5FD]">{pct}%</span>
        </div>
      )}
      <div
        className="w-full h-2 rounded-full bg-[#EFF2FA] dark:bg-[#232A45] overflow-hidden"
        role="progressbar"
        aria-valuenow={pct}
        aria-valuemin={0}
        aria-valuemax={100}
      >
        <div
          className={`h-full rounded-full transition-all duration-300 ${
            completed ? 'bg-[#22A99A]' : 'bg-[#4F63E6]'
          }`}
          style={{ width: `${pct}%` }}
        />
      </div>
    </div>
  );
}

/* 6. LessonCard — Clean unboxed metadata, max 2-line title, accessible save button */
interface LessonCardProps {
  lesson: Lesson;
  progress?: LessonProgress;
  isSaved: boolean;
  gradeBand: GradeBand;
  onOpen: () => void;
  onToggleSave: () => void;
}

export function LessonCard({
  lesson,
  progress,
  isSaved,
  gradeBand,
  onOpen,
  onToggleSave,
}: LessonCardProps) {
  const teacher = TEACHERS.find((t) => t.id === lesson.teacherId);
  const subject = SUBJECTS.find((s) => s.id === lesson.subjectId);
  const outline = lesson.outlineId ? OUTLINES[lesson.outlineId] : undefined;
  const status = getLessonStatus(progress);
  const isEarly = gradeBand === GradeBand.Early;

  const formatLabels: string[] = [];
  if (lesson.youtubeStatus !== 'none') formatLabels.push('Video');
  if (outline && outline.format !== OutlineFormat.None) formatLabels.push('Đề cương');
  if (lesson.exerciseSetId) formatLabels.push('Bài tập');

  return (
    <article className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl overflow-hidden flex flex-col transition-all duration-150 hover:border-[#4F63E6]/35">
      <div
        onClick={onOpen}
        onKeyDown={(e) => {
          if (e.key === 'Enter' || e.key === ' ') {
            e.preventDefault();
            onOpen();
          }
        }}
        role="button"
        tabIndex={0}
        className="relative aspect-[16/10] w-full overflow-hidden bg-[#EFF2FA] dark:bg-[#232A45] cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-[#4F63E6]"
        aria-label={`Mở bài học ${lesson.title}`}
      >
        <CoverArtwork src={lesson.thumbnailURL} alt={lesson.title} theme={lesson.coverTheme} />
        {lesson.visibility === ContentVisibility.GroupOnly && (
          <div className="absolute top-3 left-3 bg-[#202640]/85 text-white text-xs font-medium px-2.5 py-1 rounded-xl flex items-center gap-1.5 backdrop-blur-sm">
            <Lock size={12} />
            <span>Nội dung nhóm</span>
          </div>
        )}
      </div>

      <div className={`${isEarly ? 'p-5' : 'p-4'} flex-1 flex flex-col justify-between gap-3`}>
        <div>
          <div className="flex items-start justify-between gap-2">
            <button
              type="button"
              onClick={onOpen}
              className={`font-display font-bold text-left text-[#202640] dark:text-[#F3F5FD] hover:text-[#4F63E6] dark:hover:text-[#8190F7] transition-colors line-clamp-2 leading-snug cursor-pointer ${
                isEarly ? 'text-[1.1rem]' : 'text-base'
              }`}
            >
              {lesson.title}
            </button>

            <button
              type="button"
              onClick={(e) => {
                e.stopPropagation();
                onToggleSave();
              }}
              aria-label={isSaved ? 'Bỏ lưu bài giảng' : 'Lưu bài giảng'}
              aria-pressed={isSaved}
              className="min-w-[44px] min-h-[44px] -mt-2 -mr-2 flex items-center justify-center rounded-xl text-[#687089] dark:text-[#A5AEC8] hover:text-[#4F63E6] dark:hover:text-[#8190F7] hover:bg-[#EFF2FA] dark:hover:bg-[#232A45] transition-colors shrink-0 cursor-pointer"
            >
              <Bookmark
                size={20}
                className={isSaved ? 'fill-[#4F63E6] text-[#4F63E6] dark:fill-[#8190F7] dark:text-[#8190F7]' : ''}
              />
            </button>
          </div>

          {/* Unboxed clean metadata with typographic separators */}
          <div className="mt-1.5 text-xs text-[#687089] dark:text-[#A5AEC8] flex flex-wrap items-center gap-x-1.5 gap-y-0.5">
            <span className="font-medium text-[#202640]/80 dark:text-[#F3F5FD]/85">
              {teacher?.name}
            </span>
            <span aria-hidden="true">·</span>
            <span>{subject?.shortName}</span>
            <span aria-hidden="true">·</span>
            <span>Lớp {lesson.gradeId}</span>
          </div>

          {formatLabels.length > 0 && (
            <div className="mt-2 text-xs font-medium text-[#4F63E6] dark:text-[#8190F7] flex items-center gap-x-1.5">
              {formatLabels.map((lbl, i) => (
                <React.Fragment key={lbl}>
                  {i > 0 && <span className="text-[#687089]/50" aria-hidden="true">·</span>}
                  <span>{lbl}</span>
                </React.Fragment>
              ))}
            </div>
          )}
        </div>

        <div className="pt-2 border-t border-[#202640]/6 dark:border-white/8 flex items-center justify-between gap-3">
          {status === 'completed' ? (
            <div className="flex items-center gap-1.5 text-xs font-semibold text-[#177A6F] dark:text-[#4AD6C6]">
              <CheckCircle2 size={16} />
              <span>Đã hoàn thành</span>
            </div>
          ) : status === 'in_progress' && progress ? (
            <div className="flex-1">
              <ProgressIndicator
                value={progress.videoProgress > 0 ? progress.videoProgress : 0.5}
                label="Đang học"
              />
            </div>
          ) : (
            <span className="text-xs text-[#687089] dark:text-[#A5AEC8]">
              {lesson.durationLabel ? `Khoảng ${lesson.durationLabel}` : 'Tài liệu đọc'}
            </span>
          )}

          <button
            type="button"
            onClick={onOpen}
            className={`font-semibold text-sm text-[#4F63E6] dark:text-[#8190F7] hover:underline whitespace-nowrap shrink-0 cursor-pointer ${
              isEarly ? 'min-h-[44px] px-3 bg-[#4F63E6]/10 rounded-xl' : ''
            }`}
          >
            {status === 'in_progress' ? 'Học tiếp' : isEarly ? 'Xem bài' : 'Mở bài'}
          </button>
        </div>
      </div>
    </article>
  );
}

/* 7. FilterChip — Interactive removable active filter chip */
export function FilterChip({ label, onRemove }: { label: string; onRemove: () => void }) {
  return (
    <button
      type="button"
      onClick={onRemove}
      className="min-h-[38px] inline-flex items-center gap-1.5 px-3.5 rounded-xl bg-[#4F63E6]/12 dark:bg-[#6D7EF2]/20 text-[#3F52D6] dark:text-[#A6B2FF] text-xs font-semibold hover:bg-[#4F63E6]/20 transition-colors cursor-pointer whitespace-nowrap shrink-0"
      aria-label={`Xóa bộ lọc ${label}`}
    >
      <span>{label}</span>
      <X size={14} />
    </button>
  );
}

/* 8. AttachmentRow */
interface AttachmentRowProps {
  attachment: Attachment;
  isDownloaded: boolean;
  isOffline: boolean;
  onOpen: () => void;
  onDownload: () => void;
}

export function AttachmentRow({
  attachment,
  isDownloaded,
  isOffline,
  onOpen,
  onDownload,
}: AttachmentRowProps) {
  const isPdf = attachment.mimeType === 'application/pdf';
  const formatText = isPdf ? 'Tài liệu PDF' : 'Tệp Word (.docx)';

  return (
    <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-2xl p-4 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
      <button
        type="button"
        onClick={onOpen}
        className="flex items-start sm:items-center gap-3.5 text-left min-w-0 flex-1 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#4F63E6] rounded-xl"
      >
        <div
          className={`w-11 h-11 rounded-2xl flex items-center justify-center shrink-0 ${
            isPdf
              ? 'bg-[#4F63E6]/12 text-[#4F63E6] dark:text-[#8190F7]'
              : 'bg-[#FFCB66]/25 text-[#A46509] dark:text-[#FFCB66]'
          }`}
        >
          <FileText size={22} />
        </div>
        <div className="min-w-0">
          <div className="font-semibold text-sm text-[#202640] dark:text-[#F3F5FD] leading-snug">
            {attachment.title}
          </div>
          <div className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-1 flex flex-wrap items-center gap-x-1.5">
            <span>{formatText}</span>
            <span aria-hidden="true">·</span>
            <span className="tabular-nums">{attachment.fileSize}</span>
            <span aria-hidden="true">·</span>
            <span>
              {isDownloaded
                ? 'Đã lưu đọc offline'
                : attachment.allowDownload
                ? 'Cho phép tải xuống'
                : 'Chỉ đọc trực tuyến'}
            </span>
          </div>
        </div>
      </button>

      <div className="flex items-center gap-2 shrink-0">
        <button
          type="button"
          onClick={onOpen}
          className="min-h-[44px] px-4 rounded-xl bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD] text-sm font-semibold hover:bg-[#E2E7F7] dark:hover:bg-[#2D3659] transition-colors cursor-pointer whitespace-nowrap"
        >
          Mở xem
        </button>
        {attachment.allowDownload && (
          <button
            type="button"
            disabled={isOffline && !isDownloaded}
            onClick={onDownload}
            className={`min-h-[44px] px-3.5 rounded-xl text-sm font-semibold inline-flex items-center gap-1.5 transition-colors cursor-pointer whitespace-nowrap disabled:opacity-45 ${
              isDownloaded
                ? 'bg-[#22A99A]/15 text-[#177A6F] dark:text-[#4AD6C6]'
                : 'bg-[#4F63E6] text-white hover:bg-[#3F52D6]'
            }`}
          >
            {isDownloaded ? <CheckCircle2 size={16} /> : <Download size={16} />}
            <span>{isDownloaded ? 'Đã tải' : 'Tải về'}</span>
          </button>
        )}
      </div>
    </div>
  );
}

/* 9. EmptyStateView */
interface EmptyStateViewProps {
  title: string;
  description: string;
  actionLabel?: string;
  onAction?: () => void;
}

export function EmptyStateView({ title, description, actionLabel, onAction }: EmptyStateViewProps) {
  return (
    <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-8 text-center flex flex-col items-center justify-center max-w-lg mx-auto">
      <svg width="96" height="84" viewBox="0 0 96 84" fill="none" aria-hidden="true" className="mb-4">
        <rect x="14" y="18" width="68" height="50" rx="14" fill="#4F63E6" fillOpacity="0.1" />
        <rect x="24" y="10" width="48" height="56" rx="10" fill="#FFFFFF" className="dark:fill-[#232A45]" stroke="#4F63E6" strokeWidth="2" />
        <path d="M34 26H62M34 36H56M34 46H48" stroke="#22A99A" strokeWidth="3" strokeLinecap="round" />
        <circle cx="72" cy="58" r="12" fill="#FFCB66" />
        <path d="M72 53V63M67 58H77" stroke="#202640" strokeWidth="2.5" strokeLinecap="round" />
      </svg>
      <h3 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">{title}</h3>
      <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-1.5 leading-relaxed max-w-sm">
        {description}
      </p>
      {actionLabel && onAction && (
        <div className="mt-5">
          <PrimaryButton onClick={onAction}>{actionLabel}</PrimaryButton>
        </div>
      )}
    </div>
  );
}

/* 10. ErrorStateView */
interface ErrorStateViewProps {
  isOffline?: boolean;
  title?: string;
  description: string;
  onRetry: () => void;
}

export function ErrorStateView({
  isOffline = false,
  title,
  description,
  onRetry,
}: ErrorStateViewProps) {
  return (
    <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 rounded-3xl p-8 text-center flex flex-col items-center max-w-lg mx-auto">
      <div
        className={`w-14 h-14 rounded-2xl flex items-center justify-center mb-4 ${
          isOffline
            ? 'bg-[#FFCB66]/25 text-[#A46509] dark:text-[#FFCB66]'
            : 'bg-rose-500/12 text-rose-600 dark:text-rose-400'
        }`}
      >
        {isOffline ? <WifiOff size={28} /> : <AlertCircle size={28} />}
      </div>
      <h3 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
        {title || (isOffline ? 'Hiện chưa có kết nối mạng' : 'Không thể tải nội dung')}
      </h3>
      <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-1.5 leading-relaxed max-w-sm">
        {description}
      </p>
      <div className="mt-5">
        <PrimaryButton onClick={onRetry}>
          <RefreshCw size={18} />
          <span>Thử lại</span>
        </PrimaryButton>
      </div>
    </div>
  );
}

/* 11. LoadingSkeleton */
export function LoadingSkeleton({ count = 3 }: { count?: number }) {
  return (
    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5" aria-busy="true" aria-label="Đang tải bài học">
      {Array.from({ length: count }).map((_, idx) => (
        <div
          key={idx}
          className="bg-white dark:bg-[#1A2035] border border-[#202640]/6 dark:border-white/8 rounded-3xl overflow-hidden animate-pulse"
        >
          <div className="aspect-[16/10] bg-[#EFF2FA] dark:bg-[#232A45]" />
          <div className="p-4 space-y-3">
            <div className="h-5 bg-[#EFF2FA] dark:bg-[#232A45] rounded-lg w-4/5" />
            <div className="h-3.5 bg-[#EFF2FA] dark:bg-[#232A45] rounded-lg w-3/5" />
            <div className="h-3 bg-[#EFF2FA] dark:bg-[#232A45] rounded-lg w-2/5" />
          </div>
        </div>
      ))}
    </div>
  );
}

/* 12. AudioGuideButton — Strictly user-triggered read-aloud for Grades 1-2 */
export function AudioGuideButton({
  speaking,
  onClick,
  label = 'Nghe hướng dẫn',
}: {
  speaking: boolean;
  onClick: () => void;
  label?: string;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={`min-h-[46px] px-4 rounded-2xl inline-flex items-center gap-2 text-sm font-semibold transition-colors cursor-pointer whitespace-nowrap ${
        speaking
          ? 'bg-[#22A99A] text-white'
          : 'bg-[#FFCB66]/35 dark:bg-[#FFCB66]/20 text-[#202640] dark:text-[#FFE3A6] hover:bg-[#FFCB66]/55'
      }`}
    >
      <Volume2 size={18} />
      <span>{speaking ? 'Đang đọc — Chạm để dừng' : label}</span>
    </button>
  );
}

/* 13. YouTubePlayerView — Official youtube-nocookie embed + honest unavailable/not-linked handling */
interface YouTubePlayerViewProps {
  lesson: Lesson;
  isOffline: boolean;
  onRecordWatchCheckIn?: () => void;
}

export function YouTubePlayerView({ lesson, isOffline, onRecordWatchCheckIn }: YouTubePlayerViewProps) {
  const [embedRequested, setEmbedRequested] = useState(false);

  if (lesson.youtubeStatus === 'none') {
    return null;
  }

  return (
    <div className="w-full rounded-3xl overflow-hidden border border-[#202640]/10 dark:border-white/10 bg-[#14182B] aspect-video relative">
      {isOffline ? (
        <div className="w-full h-full flex flex-col items-center justify-center p-6 text-center text-white">
          <WifiOff size={32} className="text-[#FFCB66] mb-3" />
          <div className="font-display font-bold text-base">Cần kết nối mạng để xem video YouTube</div>
          <p className="text-xs text-white/75 mt-1.5 max-w-md leading-relaxed">
            Video YouTube không hỗ trợ tải về thiết bị. Con vẫn có thể đọc đề cương và tài liệu PDF đã tải xuống khi ngoại tuyến.
          </p>
        </div>
      ) : lesson.youtubeStatus === 'embeddable' && lesson.youtubeVideoId ? (
        embedRequested ? (
          <iframe
            className="w-full h-full"
            src={`https://www.youtube-nocookie.com/embed/${lesson.youtubeVideoId}?rel=0&modestbranding=1`}
            title={lesson.title}
            allow="accelerometer; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
            allowFullScreen
          />
        ) : (
          <div className="w-full h-full relative flex flex-col items-center justify-center p-6 text-center">
            <div className="absolute inset-0 opacity-30">
              <CoverArtwork src={lesson.thumbnailURL} alt={lesson.title} theme={lesson.coverTheme} />
            </div>
            <div className="relative z-10 flex flex-col items-center max-w-md">
              <button
                type="button"
                onClick={() => {
                  setEmbedRequested(true);
                  onRecordWatchCheckIn?.();
                }}
                className="min-h-[56px] px-6 rounded-2xl bg-[#4F63E6] hover:bg-[#3F52D6] text-white font-semibold inline-flex items-center gap-2.5 shadow-lg cursor-pointer transition-transform active:scale-95"
              >
                <PlayCircle size={24} />
                <span>Mở trình phát YouTube chính thức</span>
              </button>
              <p className="text-xs text-white/85 mt-3 leading-relaxed bg-black/45 px-3.5 py-2 rounded-xl backdrop-blur-sm">
                {lesson.youtubeNote}
              </p>
            </div>
          </div>
        )
      ) : (
        <div className="w-full h-full flex flex-col items-center justify-center p-6 text-center text-white bg-gradient-to-br from-[#202640] to-[#151A2E]">
          <div className="w-12 h-12 rounded-2xl bg-white/10 flex items-center justify-center mb-3 text-[#FFCB66]">
            {lesson.youtubeStatus === 'unavailable' ? <AlertCircle size={26} /> : <PlayCircle size={26} />}
          </div>
          <div className="font-display font-bold text-base">
            {lesson.youtubeStatus === 'unavailable'
              ? 'Video hiện không thể phát nhúng'
              : 'Video minh họa chưa gắn liên kết YouTube'}
          </div>
          <p className="text-xs text-white/80 mt-2 max-w-md leading-relaxed">
            {lesson.youtubeNote ||
              'Bài giảng minh họa này chưa có mã video YouTube hợp lệ. Con hãy xem mục Đề cương và Luyện tập ngay bên dưới.'}
          </p>
        </div>
      )}
    </div>
  );
}
