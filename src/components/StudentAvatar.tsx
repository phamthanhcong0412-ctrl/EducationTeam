import React from 'react';
import { AVATAR_OPTIONS } from '../data/mockCatalog';

interface StudentAvatarProps {
  avatarId: string;
  size?: number;
  className?: string;
}

/**
 * Custom friendly geometric SVG avatars for Vietnamese primary/middle students
 * (No emoji used as primary icon system).
 */
export function StudentAvatar({ avatarId, size = 48, className = '' }: StudentAvatarProps) {
  const preset = AVATAR_OPTIONS.find((a) => a.id === avatarId) || AVATAR_OPTIONS[0];

  return (
    <div
      style={{ width: size, height: size, backgroundColor: preset.bg }}
      className={`rounded-full flex items-center justify-center shrink-0 overflow-hidden select-none border border-black/5 dark:border-white/10 ${className}`}
      aria-label={preset.label}
    >
      <svg viewBox="0 0 48 48" width={size * 0.72} height={size * 0.72} fill="none" aria-hidden="true">
        {preset.id === 'owl' && (
          <>
            <ellipse cx="24" cy="27" rx="14" ry="15" fill={preset.accent} />
            <circle cx="18.5" cy="22" r="5" fill="#FFFFFF" />
            <circle cx="29.5" cy="22" r="5" fill="#FFFFFF" />
            <circle cx="18.5" cy="22" r="2.2" fill="#202640" />
            <circle cx="29.5" cy="22" r="2.2" fill="#202640" />
            <path d="M24 25L21.5 29H26.5L24 25Z" fill="#FFCB66" />
            <path d="M13 13L17 17M35 13L31 17" stroke={preset.accent} strokeWidth="3.5" strokeLinecap="round" />
          </>
        )}
        {preset.id === 'sprout' && (
          <>
            <path d="M24 39V22" stroke={preset.accent} strokeWidth="3.5" strokeLinecap="round" />
            <path d="M24 25C15 25 11 18 12 12C19 12 24 17 24 25Z" fill={preset.accent} />
            <path d="M24 22C33 22 37 15 36 9C29 9 24 14 24 22Z" fill="#FFCB66" />
            <ellipse cx="24" cy="39" rx="9" ry="2.5" fill={preset.accent} fillOpacity="0.25" />
          </>
        )}
        {preset.id === 'sun' && (
          <>
            <circle cx="24" cy="24" r="10" fill="#FFCB66" stroke={preset.accent} strokeWidth="2.5" />
            {[0, 45, 90, 135, 180, 225, 270, 315].map((deg) => (
              <line
                key={deg}
                x1="24"
                y1="7"
                x2="24"
                y2="11"
                stroke={preset.accent}
                strokeWidth="3"
                strokeLinecap="round"
                transform={`rotate(${deg} 24 24)`}
              />
            ))}
            <circle cx="20.5" cy="23" r="1.4" fill="#202640" />
            <circle cx="27.5" cy="23" r="1.4" fill="#202640" />
            <path d="M20.5 27C22 28.8 26 28.8 27.5 27" stroke="#202640" strokeWidth="1.8" strokeLinecap="round" />
          </>
        )}
        {preset.id === 'star' && (
          <>
            <path
              d="M24 8L28.6 17.5L39 19L31.5 26.2L33.3 36.6L24 31.6L14.7 36.6L16.5 26.2L9 19L19.4 17.5L24 8Z"
              fill={preset.accent}
              stroke="#FFCB66"
              strokeWidth="2"
              strokeLinejoin="round"
            />
            <circle cx="21" cy="23" r="1.4" fill="#FFFFFF" />
            <circle cx="27" cy="23" r="1.4" fill="#FFFFFF" />
          </>
        )}
        {preset.id === 'book' && (
          <>
            <path d="M10 14C15 12 20 13 24 16C28 13 33 12 38 14V35C33 33 28 34 24 37C20 34 15 33 10 35V14Z" fill={preset.accent} />
            <path d="M24 16V37" stroke="#FFFFFF" strokeWidth="2.5" />
            <path d="M14 20H20M14 25H19M28 20H34M28 25H33" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" />
          </>
        )}
        {preset.id === 'rabbit' && (
          <>
            <ellipse cx="18" cy="14" rx="3.5" ry="9" fill={preset.accent} />
            <ellipse cx="30" cy="14" rx="3.5" ry="9" fill={preset.accent} />
            <circle cx="24" cy="28" r="12" fill={preset.accent} />
            <circle cx="20" cy="26" r="1.7" fill="#FFFFFF" />
            <circle cx="28" cy="26" r="1.7" fill="#FFFFFF" />
            <ellipse cx="24" cy="30" rx="2.5" ry="1.8" fill="#FFCB66" />
          </>
        )}
      </svg>
    </div>
  );
}
