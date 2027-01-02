import React from 'react';

export interface SubjectPastelPalette {
  bg: string;
  darkBg: string;
  label: string;
}

export function getSubjectPalette(subjectId: string): SubjectPastelPalette {
  switch (subjectId) {
    case 'math':
      return { bg: 'bg-[#FCECEE]', darkBg: 'dark:bg-[#34252C]', label: 'Toán học' };
    case 'vietnamese':
    case 'literature':
      return { bg: 'bg-[#FEF8D4]', darkBg: 'dark:bg-[#312E1F]', label: 'Tiếng Việt' };
    case 'science':
      return { bg: 'bg-[#E3F7ED]', darkBg: 'dark:bg-[#1D3028]', label: 'Khoa học' };
    case 'english':
    case 'social-studies':
    default:
      return { bg: 'bg-[#E6F5FA]', darkBg: 'dark:bg-[#1E2E36]', label: 'Môn học' };
  }
}

export function getInitials(name: string): string {
  const cleaned = name
    .replace(/^(Cô|Thầy)\s+/i, '')
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  if (cleaned.length === 0) return 'C';
  if (cleaned.length === 1) return cleaned[0].slice(0, 2).toUpperCase();
  return (cleaned[0][0] + cleaned[cleaned.length - 1][0]).toUpperCase();
}

/**
 * Hand-crafted ink + pastel SVG illustrations matching the user's Stitch design language.
 */
export function SubjectInkIllustration({
  subjectId,
  className = 'w-8 h-8',
}: {
  subjectId: string;
  className?: string;
}) {
  if (subjectId === 'math') {
    return (
      <svg className={className} viewBox="0 0 36 36" fill="none" aria-hidden="true">
        <circle cx="21" cy="14" r="9" fill="#F5B7B8" />
        <rect x="6" y="7" width="11" height="11" rx="3" fill="#FFFFFF" stroke="#27293F" strokeWidth="2" />
        <path d="M11.5 10.5v4.5M10 12l1.5-1.5" stroke="#27293F" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
        <circle cx="24.5" cy="12.5" r="4.5" stroke="#27293F" strokeWidth="2" />
        <path d="M21 26h9M25.5 21.5v9" stroke="#27293F" strokeWidth="2" strokeLinecap="round" />
        <rect x="6" y="21" width="11" height="9" rx="2.5" fill="#F9E368" stroke="#27293F" strokeWidth="2" />
      </svg>
    );
  }

  if (subjectId === 'vietnamese' || subjectId === 'literature') {
    return (
      <svg className={className} viewBox="0 0 36 36" fill="none" aria-hidden="true">
        <circle cx="22" cy="16" r="9" fill="#F9E368" />
        <path
          d="M7 9.5C7 8.4 7.9 7.5 9 7.5h7c1.1 0 2 .9 2 2v19c0-1.1-.9-2-2-2H9c-1.1 0-2 .9-2 2v-19z"
          fill="#FFFFFF"
          stroke="#27293F"
          strokeWidth="2"
          strokeLinejoin="round"
        />
        <path
          d="M29 9.5c0-1.1-.9-2-2-2h-7c-1.1 0-2 .9-2 2v19c0-1.1.9-2 2-2h7c1.1 0 2 .9 2 2v-19z"
          fill="#8DE2B8"
          stroke="#27293F"
          strokeWidth="2"
          strokeLinejoin="round"
        />
      </svg>
    );
  }

  if (subjectId === 'science') {
    return (
      <svg className={className} viewBox="0 0 36 36" fill="none" aria-hidden="true">
        <circle cx="15" cy="18" r="9" fill="#8DE2B8" />
        <polygon points="18,7 29,26 7,26" fill="#FFFFFF" stroke="#27293F" strokeWidth="2" strokeLinejoin="round" />
        <circle cx="25" cy="12" r="4.5" fill="#F5B7B8" stroke="#27293F" strokeWidth="2" />
      </svg>
    );
  }

  return (
    <svg className={className} viewBox="0 0 36 36" fill="none" aria-hidden="true">
      <circle cx="20" cy="18" r="9" fill="#AEE0ED" />
      <path
        d="M23.5 7.5l5 5L13 28l-6.5 1.5L8 23 23.5 7.5z"
        fill="#F9E368"
        stroke="#27293F"
        strokeWidth="2"
        strokeLinejoin="round"
      />
      <path d="M20 11l5 5" stroke="#27293F" strokeWidth="2" strokeLinecap="round" />
    </svg>
  );
}

/**
 * 16:9 lesson preview illustration matching ChiTietBaiHoc.html (two paper strips & math emblem).
 */
export function LessonHeroDiagram({ subjectId }: { subjectId: string }) {
  if (subjectId === 'math') {
    return (
      <svg className="w-40 sm:w-44 h-24 sm:h-28" viewBox="0 0 160 96" fill="none" aria-hidden="true">
        <circle cx="80" cy="48" r="38" fill="#F5B7B8" opacity="0.55" />
        <rect x="18" y="16" width="60" height="28" rx="6" fill="#FFFFFF" stroke="#27293F" strokeWidth="2" />
        <line x1="48" y1="16" x2="48" y2="44" stroke="#27293F" strokeWidth="2" />
        <rect x="18" y="52" width="60" height="28" rx="6" fill="#8DE2B8" stroke="#27293F" strokeWidth="2" />
        <line x1="33" y1="52" x2="33" y2="80" stroke="#27293F" strokeWidth="2" />
        <line x1="48" y1="52" x2="48" y2="80" stroke="#27293F" strokeWidth="2" />
        <line x1="63" y1="52" x2="63" y2="80" stroke="#27293F" strokeWidth="2" />
        <path d="M88 48h14M96 42l6 6-6 6" stroke="#27293F" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" />
        <circle cx="128" cy="48" r="18" fill="#F9E368" stroke="#27293F" strokeWidth="2" />
        <path d="M122 48h12M128 42v12" stroke="#27293F" strokeWidth="2.5" strokeLinecap="round" />
      </svg>
    );
  }

  return (
    <div className="w-20 h-20 rounded-2xl bg-white border-2 border-[#27293F] flex items-center justify-center">
      <SubjectInkIllustration subjectId={subjectId} className="w-12 h-12" />
    </div>
  );
}
