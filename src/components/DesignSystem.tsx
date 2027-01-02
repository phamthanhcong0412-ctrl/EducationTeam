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
      className={`inline-flex items-center gap-1 p-1 rounded-2xl bg-[#ECEFF7] dark:bg-[#1B2238] overflow-x-auto max-w-full no-scrollbar ${
        compact ? '' : 'flex-wrap'
      }`}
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
            className={`min-h-[38px] px-3.5 rounded-xl font-semibold text-xs sm:text-sm whitespace-nowrap shrink-0 transition-all duration-150 cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#4458DC] ${
              active
                ? 'bg-white dark:bg-[#2A3352] text-[#1B2138] dark:text-[#F2F4FC] shadow-sm'
                : 'text-[#5F6882] dark:text-[#A1ABC4] hover:text-[#1B2138] dark:hover:text-white'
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

const SUBJECT_TONES: Record<
  string,
  { surface: string; iconBg: string; iconText: string; cover: string }
> = {
  math: {
    surface: 'bg-[#EEF1FB] dark:bg-[#1D2542] hover:bg-[#E5EAFA] dark:hover:bg-[#242E52]',
    iconBg: 'bg-[#4458DC]/12 dark:bg-[#7282F4]/20',
    iconText: 'text-[#3B4ED1] dark:text-[#98A4FB]',
    cover: '/src/assets/images/cover_math_editorial_1798847455253.jpg',
  },
  vietnamese: {
    surface: 'bg-[#EAF5F3] dark:bg-[#16302E] hover:bg-[#DFF0ED] dark:hover:bg-[#1C3B38]',
    iconBg: 'bg-[#1E9C8E]/14 dark:bg-[#34C4B4]/20',
    iconText: 'text-[#157D72] dark:text-[#66DCCE]',
    cover: '/src/assets/images/cover_vietnamese_editorial_1798847451076.jpg',
  },
  literature: {
    surface: 'bg-[#EAF5F3] dark:bg-[#16302E] hover:bg-[#DFF0ED] dark:hover:bg-[#1C3B38]',
    iconBg: 'bg-[#1E9C8E]/14 dark:bg-[#34C4B4]/20',
    iconText: 'text-[#157D72] dark:text-[#66DCCE]',
    cover: '/src/assets/images/cover_vietnamese_editorial_1798847451076.jpg',
  },
  english: {
    surface: 'bg-[#FAF1EA] dark:bg-[#33231D] hover:bg-[#F4E6DA] dark:hover:bg-[#3F2B24]',
    iconBg: 'bg-[#DF7356]/15 dark:bg-[#F08E73]/20',
    iconText: 'text-[#B95237] dark:text-[#F4A18A]',
    cover: '/src/assets/images/cover_english_editorial_1798847453429.jpg',
  },
  science: {
    surface: 'bg-[#ECF6F1] dark:bg-[#17302A] hover:bg-[#E1F0E8] dark:hover:bg-[#1E3D35]',
    iconBg: 'bg-[#2A9D8F]/14 dark:bg-[#49C2B3]/20',
    iconText: 'text-[#1D7A6E] dark:text-[#6FD8CA]',
    cover: '/src/assets/images/cover_science_editorial_1798847453239.jpg',
  },
  'social-studies': {
    surface: 'bg-[#FBF4E4] dark:bg-[#31291A] hover:bg-[#F5EBD2] dark:hover:bg-[#3D3321]',
    iconBg: 'bg-[#D98A2B]/15 dark:bg-[#F5BF53]/20',
    iconText: 'text-[#9F6111] dark:text-[#F7C96B]',
    cover: '/src/assets/images/hero_study_banner_1798847451433.jpg',
  },
};

export function SubjectCard({ subject, lessonCount, gradeBand, onClick }: SubjectCardProps) {
  const isEarly = gradeBand === GradeBand.Early;
  const isUpper = gradeBand === GradeBand.Upper;
  const tone = SUBJECT_TONES[subject.id] || SUBJECT_TONES.math;

  return (
    <button
      type="button"
      onClick={onClick}
      className={`group text-left rounded-3xl transition-all duration-150 active:scale-[0.985] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#4458DC] cursor-pointer flex ${
        isEarly
          ? 'p-5 min-h-[126px] flex-col justify-between gap-4'
          : isUpper
          ? 'px-4 py-3.5 min-h-[76px] items-center gap-3.5'
          : 'p-4 min-h-[106px] flex-col justify-between gap-3'
      } ${tone.surface}`}
    >
      <div
        className={`rounded-2xl flex items-center justify-center shrink-0 transition-transform duration-150 group-hover:scale-105 ${
          isEarly ? 'w-12 h-12' : 'w-10 h-10'
        } ${tone.iconBg} ${tone.iconText}`}
      >
        <SubjectIcon name={subject.iconName} size={isEarly ? 24 : 20} />
      </div>
      <div className="min-w-0">
        <div
          className={`font-display font-bold text-[#1B2138] dark:text-[#F2F4FC] leading-snug truncate ${
            isEarly ? 'text-lg' : 'text-[0.98rem]'
          }`}
        >
          {subject.name}
        </div>
        <div className="text-xs text-[#5F6882] dark:text-[#A1ABC4] mt-0.5 tabular-nums">
          {lessonCount > 0 ? `${lessonCount} bài giảng` : 'Đang cập nhật'}
        </div>
      </div>
    </button>
  );
}

/* Resilient Image mapped to curated flat-editorial illustrations */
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

  const editorialMap: Record<typeof theme, string> = {
    math: '/src/assets/images/cover_math_editorial_1798847455253.jpg',
    vietnamese: '/src/assets/images/cover_vietnamese_editorial_1798847451076.jpg',
    science: '/src/assets/images/cover_science_editorial_1798847453239.jpg',
    english: '/src/assets/images/cover_english_editorial_1798847453429.jpg',
    history: '/src/assets/images/hero_study_banner_1798847451433.jpg',
  };

  const resolvedSrc = src || editorialMap[theme];

  if (resolvedSrc && !failed) {
    return (
      <img
        src={resolvedSrc}
        alt={alt}
        referrerPolicy="no-referrer"
        onError={() => setFailed(true)}
        className={`w-full h-full object-cover ${className}`}
      />
    );
  }

  return (
    <div
      className={`w-full h-full bg-[#EEF1FB] dark:bg-[#1D2542] flex items-center justify-center p-4 select-none ${className}`}
      role="img"
      aria-label={alt}
    >
      <BookOpen size={36} className="text-[#4458DC]/45" />
    </div>
  );
}

/* 4. TeacherCard — Compact, trustworthy editorial teacher strip */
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
      className={`bg-white dark:bg-[#171C2F] rounded-3xl flex flex-col sm:flex-row sm:items-center gap-4 justify-between transition-colors ${
        featured
          ? 'p-4 sm:p-5 shadow-card border border-[#1B2138]/6 dark:border-white/8'
          : 'p-5 shadow-card border border-[#1B2138]/6 dark:border-white/8'
      }`}
    >
      <div className="flex items-center gap-4 min-w-0">
        <button
          type="button"
          onClick={onOpenProfile}
          className="w-14 h-14 sm:w-16 sm:h-16 rounded-2xl overflow-hidden shrink-0 bg-[#EEF1F8] dark:bg-[#202740] cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#4458DC]"
          aria-label={`Xem hồ sơ ${teacher.name}`}
        >
          {!imgError ? (
            <img
              src={teacher.avatarURL}
              alt={teacher.name}
              referrerPolicy="no-referrer"
              onError={() => setImgError(true)}
              className="w-full h-full object-cover object-top"
            />
          ) : (
            <div className="w-full h-full flex items-center justify-center font-display font-bold text-lg text-[#4458DC]">
              {teacher.name.slice(0, 1)}
            </div>
          )}
        </button>

        <div className="min-w-0 flex-1">
          <div className="text-xs font-medium text-[#5F6882] dark:text-[#A1ABC4]">
            {teacher.isPrimary ? 'Giáo viên chính' : 'Giáo viên minh họa'}
            <span className="mx-1.5" aria-hidden="true">·</span>
            <span>Lớp {minG}–{maxG}</span>
          </div>
          <button
            type="button"
            onClick={onOpenProfile}
            className="font-display font-bold text-base sm:text-lg text-[#1B2138] dark:text-[#F2F4FC] hover:text-[#4458DC] dark:hover:text-[#8996F7] transition-colors text-left cursor-pointer truncate block max-w-full mt-0.5"
          >
            {teacher.name}
          </button>
          <div className="text-xs sm:text-sm text-[#5F6882] dark:text-[#A1ABC4] mt-0.5 truncate">
            {subjectNames}
          </div>
          {!featured && (
            <p className="text-sm text-[#5F6882] dark:text-[#A1ABC4] mt-1.5 line-clamp-2 leading-relaxed">
              {teacher.bio}
            </p>
          )}
        </div>
      </div>

      <div className="flex items-center gap-2 shrink-0">
        <button
          type="button"
          onClick={onOpenProfile}
          className="min-h-[42px] px-4 rounded-xl text-sm font-semibold text-[#1B2138] dark:text-[#F2F4FC] bg-[#EEF1F8] dark:bg-[#232B47] hover:bg-[#E2E7F5] dark:hover:bg-[#2B3557] transition-colors whitespace-nowrap shrink-0 cursor-pointer"
        >
          Xem hồ sơ
        </button>
        <button
          type="button"
          onClick={onToggleFollow}
          aria-pressed={isFollowed}
          className={`min-h-[42px] px-4 rounded-xl text-sm font-semibold transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
            isFollowed
              ? 'bg-[#1E9C8E]/12 text-[#157D72] dark:text-[#5DD4C6] hover:bg-[#1E9C8E]/20'
              : 'bg-[#4458DC] text-white hover:bg-[#3548C9]'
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
    <article className="group bg-white dark:bg-[#171C2F] border border-[#1B2138]/6 dark:border-white/8 rounded-[22px] overflow-hidden flex flex-col shadow-card transition-all duration-150 hover:-translate-y-0.5 hover:border-[#4458DC]/30">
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
        className="relative aspect-[16/10] w-full overflow-hidden bg-[#EEF1F8] dark:bg-[#202740] cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-[#4458DC]"
        aria-label={`Mở bài học ${lesson.title}`}
      >
        <CoverArtwork
          src={lesson.thumbnailURL}
          alt={lesson.title}
          theme={lesson.coverTheme}
          className="transition-transform duration-300 group-hover:scale-[1.03]"
        />
        {lesson.visibility === ContentVisibility.GroupOnly && (
          <div className="absolute top-3 left-3 bg-[#1B2138]/85 text-white text-xs font-medium px-2.5 py-1 rounded-lg flex items-center gap-1.5 backdrop-blur-sm">
            <Lock size={12} />
            <span>Nhóm riêng</span>
          </div>
        )}
      </div>

      <div className={`${isEarly ? 'p-5' : 'p-4'} flex-1 flex flex-col justify-between gap-3`}>
        <div>
          <div className="flex items-start justify-between gap-2">
            <div className="min-w-0">
              <div className="text-xs font-medium text-[#5F6882] dark:text-[#A1ABC4] flex items-center gap-1.5 mb-1">
                <span className="text-[#4458DC] dark:text-[#8996F7] font-semibold">
                  {subject?.shortName}
                </span>
                <span aria-hidden="true">·</span>
                <span>Lớp {lesson.gradeId}</span>
                {formatLabels.length > 0 && (
                  <>
                    <span aria-hidden="true">·</span>
                    <span className="truncate">{formatLabels.join(' · ')}</span>
                  </>
                )}
              </div>
              <button
                type="button"
                onClick={onOpen}
                className={`font-display font-bold text-left text-[#1B2138] dark:text-[#F2F4FC] group-hover:text-[#4458DC] dark:group-hover:text-[#8996F7] transition-colors line-clamp-2 leading-snug cursor-pointer ${
                  isEarly ? 'text-[1.08rem]' : 'text-[0.98rem]'
                }`}
              >
                {lesson.title}
              </button>
            </div>

            <button
              type="button"
              onClick={(e) => {
                e.stopPropagation();
                onToggleSave();
              }}
              aria-label={isSaved ? 'Bỏ lưu bài giảng' : 'Lưu bài giảng'}
              aria-pressed={isSaved}
              className="min-w-[40px] min-h-[40px] -mt-1 -mr-1.5 flex items-center justify-center rounded-xl text-[#5F6882] dark:text-[#A1ABC4] hover:text-[#4458DC] dark:hover:text-[#8996F7] hover:bg-[#EEF1F8] dark:hover:bg-[#232B47] transition-colors shrink-0 cursor-pointer"
            >
              <Bookmark
                size={19}
                className={isSaved ? 'fill-[#4458DC] text-[#4458DC] dark:fill-[#8996F7] dark:text-[#8996F7]' : ''}
              />
            </button>
          </div>

          <div className="mt-2 text-xs text-[#5F6882] dark:text-[#A1ABC4]">
            {teacher?.name}
          </div>
        </div>

        <div className="pt-3 border-t border-[#1B2138]/6 dark:border-white/8 flex items-center justify-between gap-3">
          {status === 'completed' ? (
            <div className="flex items-center gap-1.5 text-xs font-semibold text-[#157D72] dark:text-[#5DD4C6]">
              <CheckCircle2 size={15} />
              <span>Đã hoàn thành</span>
            </div>
          ) : status === 'in_progress' && progress ? (
            <div className="flex-1">
              <ProgressIndicator
                value={progress.videoProgress > 0 ? progress.videoProgress : 0.45}
                label="Đang học"
              />
            </div>
          ) : (
            <span className="text-xs text-[#5F6882] dark:text-[#A1ABC4] tabular-nums">
              {lesson.durationLabel ? `${lesson.durationLabel}` : 'Tài liệu đọc'}
            </span>
          )}

          <button
            type="button"
            onClick={onOpen}
            className={`font-semibold text-sm text-[#4458DC] dark:text-[#8996F7] hover:underline whitespace-nowrap shrink-0 cursor-pointer ${
              isEarly ? 'min-h-[40px] px-3.5 bg-[#4458DC]/10 rounded-xl no-underline hover:bg-[#4458DC]/15' : ''
            }`}
          >
            {status === 'in_progress' ? 'Học tiếp' : isEarly ? 'Xem bài' : 'Vào học'}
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
