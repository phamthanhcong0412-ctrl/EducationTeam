import React, { useState } from 'react';
import {
  ChevronRight,
  Download,
  KeyRound,
  LogIn,
  LogOut,
  Moon,
  RotateCcw,
  ShieldCheck,
  Sun,
  Type,
  Users,
  Volume2,
} from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { AVATAR_OPTIONS, STUDY_GROUPS, TEACHERS } from '../data/mockCatalog';
import { NetworkSimulationMode, UserRole } from '../models/types';
import { StudentAvatar } from '../components/StudentAvatar';
import { GradeSelector, PrimaryButton } from '../components/DesignSystem';
import { ParentalGateModal } from '../components/ParentalGateModal';

export function ProfileScreen() {
  const {
    state,
    setGrade,
    updateProfile,
    updateSettings,
    pushRoute,
    signInDemoStudent,
    signOutToGuest,
    leaveGroup,
    reopenOnboarding,
    addArchivedLessonDemoToSaved,
    resetAllLocalData,
  } = useAppState();

  const [editingProfile, setEditingProfile] = useState(false);
  const [draftName, setDraftName] = useState(state.profile.displayName);
  const [draftAvatar, setDraftAvatar] = useState(state.profile.avatarId);

  const [showSignInBox, setShowSignInBox] = useState(false);
  const [demoEmail, setDemoEmail] = useState('student.grade3@education-app.example.com');
  const [mergeNotice, setMergeNotice] = useState<string | null>(null);

  const [parentUnlocked, setParentUnlocked] = useState(false);
  const [showParentalGate, setShowParentalGate] = useState(false);
  const [externalNotice, setExternalNotice] = useState<string | null>(null);

  const completedLessonsCount = Object.values(state.progressMap).filter((p) => p.isCompleted).length;
  const exercisesDoneCount = Object.values(state.progressMap).filter(
    (p) => p.bestExerciseScore !== undefined
  ).length;
  const followedTeachers = TEACHERS.filter((t) => state.followedTeacherIds.includes(t.id));
  const joinedGroups = STUDY_GROUPS.filter((g) => state.joinedGroupIds.includes(g.id));

  const handleSaveProfile = (e: React.FormEvent) => {
    e.preventDefault();
    updateProfile({
      displayName: draftName.trim() || 'Bạn nhỏ',
      avatarId: draftAvatar,
    });
    setEditingProfile(false);
  };

  const handleDemoSignIn = (e: React.FormEvent) => {
    e.preventDefault();
    const { mergedCount } = signInDemoStudent(demoEmail);
    setShowSignInBox(false);
    setMergeNotice(
      `Đã đăng nhập tài khoản học sinh minh họa và hợp nhất an toàn tiến độ cục bộ (${mergedCount} bài đã lưu tiến độ, không ghi đè mất dữ liệu).`
    );
  };

  return (
    <div className="space-y-6 pb-8">
      <h1 className="font-display font-bold text-2xl sm:text-3xl text-[#202640] dark:text-[#F3F5FD]">
        Cá nhân
      </h1>

      {/* Profile Header Card */}
      <section className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 space-y-5">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div className="flex items-center gap-4">
            <StudentAvatar avatarId={state.profile.avatarId} size={64} />
            <div>
              <h2 className="font-display font-bold text-xl text-[#202640] dark:text-[#F3F5FD]">
                {state.profile.displayName}
              </h2>
              <div className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-0.5">
                Lớp {state.profile.gradeId} ·{' '}
                {state.profile.role === UserRole.Student
                  ? `Tài khoản học sinh (${state.profile.accountEmail})`
                  : 'Chế độ khách (Lưu cục bộ trên thiết bị)'}
              </div>
            </div>
          </div>

          <button
            type="button"
            onClick={() => {
              setDraftName(state.profile.displayName);
              setDraftAvatar(state.profile.avatarId);
              setEditingProfile((v) => !v);
            }}
            className="min-h-[44px] px-4 rounded-2xl bg-[#EFF2FA] dark:bg-[#232A45] text-sm font-semibold text-[#202640] dark:text-[#F3F5FD] cursor-pointer self-start sm:self-auto"
          >
            {editingProfile ? 'Đóng chỉnh sửa' : 'Đổi tên & avatar'}
          </button>
        </div>

        {editingProfile && (
          <form
            onSubmit={handleSaveProfile}
            className="pt-4 border-t border-[#202640]/8 dark:border-white/10 space-y-4"
          >
            <div className="grid grid-cols-3 sm:grid-cols-6 gap-2.5">
              {AVATAR_OPTIONS.map((av) => (
                <button
                  key={av.id}
                  type="button"
                  onClick={() => setDraftAvatar(av.id)}
                  className={`p-2.5 rounded-2xl border-2 flex flex-col items-center gap-1.5 cursor-pointer ${
                    draftAvatar === av.id
                      ? 'border-[#4F63E6] bg-[#4F63E6]/10'
                      : 'border-transparent bg-[#F7F8FC] dark:bg-[#232A45]'
                  }`}
                >
                  <StudentAvatar avatarId={av.id} size={44} />
                  <span className="text-[11px] font-medium text-[#202640] dark:text-[#F3F5FD]">
                    {av.label}
                  </span>
                </button>
              ))}
            </div>
            <div className="flex flex-col sm:flex-row gap-3">
              <input
                type="text"
                maxLength={24}
                value={draftName}
                onChange={(e) => setDraftName(e.target.value)}
                className="flex-1 min-h-[46px] px-4 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45] border border-[#202640]/12 dark:border-white/12 text-[#202640] dark:text-[#F3F5FD]"
                placeholder="Tên hiển thị"
              />
              <PrimaryButton type="submit">Lưu thay đổi</PrimaryButton>
            </div>
          </form>
        )}

        {/* Simple, Calm Learning Stats (No streaks, no leaderboards) */}
        <div className="grid grid-cols-3 gap-3 pt-4 border-t border-[#202640]/6 dark:border-white/8">
          <div className="p-3.5 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45]">
            <div className="text-xs text-[#687089] dark:text-[#A5AEC8]">Bài đã hoàn thành</div>
            <div className="font-display font-bold text-2xl text-[#22A99A] tabular-nums mt-1">
              {completedLessonsCount}
            </div>
          </div>
          <div className="p-3.5 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45]">
            <div className="text-xs text-[#687089] dark:text-[#A5AEC8]">Bài luyện tập</div>
            <div className="font-display font-bold text-2xl text-[#4F63E6] dark:text-[#8190F7] tabular-nums mt-1">
              {exercisesDoneCount}
            </div>
          </div>
          <div className="p-3.5 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45]">
            <div className="text-xs text-[#687089] dark:text-[#A5AEC8]">Bài đã lưu</div>
            <div className="font-display font-bold text-2xl text-[#202640] dark:text-[#F3F5FD] tabular-nums mt-1">
              {state.savedLessonIds.length}
            </div>
          </div>
        </div>
      </section>

      {/* Current Grade */}
      <section className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 space-y-3">
        <h2 className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD]">
          Khối lớp hiện tại
        </h2>
        <p className="text-xs text-[#687089] dark:text-[#A5AEC8]">
          Đổi lớp chỉ điều chỉnh bài giảng gợi ý và mức độ trực quan, không xóa bài đã lưu hay lịch sử học.
        </p>
        <GradeSelector selectedGradeId={state.profile.gradeId} onSelect={setGrade} />
      </section>

      {/* Study Groups & Join Invite Code */}
      <section className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h2 className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD]">
              Nhóm học của cô ({joinedGroups.length})
            </h2>
            <p className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-0.5">
              Nhập mã mời để mở bài giảng dành riêng cho lớp hoặc nhóm ôn tập.
            </p>
          </div>
          <PrimaryButton onClick={() => pushRoute({ screen: 'joinGroup' })}>
            <KeyRound size={17} />
            <span>Nhập mã mời</span>
          </PrimaryButton>
        </div>

        {joinedGroups.length > 0 && (
          <div className="space-y-2.5 pt-2">
            {joinedGroups.map((g) => (
              <div
                key={g.id}
                className="p-4 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45] flex items-center justify-between gap-3"
              >
                <div className="flex items-center gap-3 min-w-0">
                  <Users size={18} className="text-[#4F63E6] shrink-0" />
                  <div className="min-w-0">
                    <div className="font-semibold text-sm text-[#202640] dark:text-[#F3F5FD] truncate">
                      {g.name}
                    </div>
                    <div className="text-xs text-[#687089] dark:text-[#A5AEC8]">
                      Mã nhóm: {g.inviteCode} · Lớp {g.gradeId}
                    </div>
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => leaveGroup(g.id)}
                  className="min-h-[40px] px-3 rounded-xl text-xs font-semibold text-rose-600 dark:text-rose-400 hover:bg-rose-500/10 cursor-pointer shrink-0"
                >
                  Rời nhóm
                </button>
              </div>
            ))}
          </div>
        )}
      </section>

      {/* Followed Teachers */}
      <section className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 space-y-3">
        <h2 className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD]">
          Giáo viên đang theo dõi ({followedTeachers.length})
        </h2>
        {followedTeachers.length === 0 ? (
          <p className="text-sm text-[#687089] dark:text-[#A5AEC8]">
            Con chưa theo dõi giáo viên nào. Hãy vào mục Khám phá → Giáo viên để theo dõi cô giáo nhé.
          </p>
        ) : (
          <div className="divide-y divide-[#202640]/6 dark:divide-white/8">
            {followedTeachers.map((t) => (
              <button
                key={t.id}
                type="button"
                onClick={() => pushRoute({ screen: 'teacher', teacherId: t.id })}
                className="w-full py-3 flex items-center justify-between gap-3 text-left cursor-pointer hover:opacity-85"
              >
                <div className="flex items-center gap-3">
                  <img
                    src={t.avatarURL}
                    alt={t.name}
                    referrerPolicy="no-referrer"
                    className="w-11 h-11 rounded-2xl object-cover"
                  />
                  <div>
                    <div className="font-semibold text-sm text-[#202640] dark:text-[#F3F5FD]">
                      {t.name}
                    </div>
                    <div className="text-xs text-[#687089] dark:text-[#A5AEC8]">{t.title}</div>
                  </div>
                </div>
                <ChevronRight size={18} className="text-[#687089]" />
              </button>
            ))}
          </div>
        )}
      </section>

      {/* Display, Typography & Sound Preferences */}
      <section className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 space-y-5">
        <h2 className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD]">
          Tùy chọn chữ, âm thanh và giao diện
        </h2>

        {/* Theme */}
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex items-center gap-3">
            {state.settings.theme === 'dark' ? <Moon size={19} /> : <Sun size={19} />}
            <span className="text-sm font-medium text-[#202640] dark:text-[#F3F5FD]">
              Chế độ giao diện
            </span>
          </div>
          <div className="inline-flex p-1 rounded-xl bg-[#EFF2FA] dark:bg-[#232A45]">
            <button
              type="button"
              onClick={() => updateSettings({ theme: 'light' })}
              className={`min-h-[38px] px-3.5 rounded-lg text-xs font-semibold cursor-pointer ${
                state.settings.theme === 'light'
                  ? 'bg-white text-[#202640] shadow-xs'
                  : 'text-[#687089] dark:text-[#A5AEC8]'
              }`}
            >
              Sáng
            </button>
            <button
              type="button"
              onClick={() => updateSettings({ theme: 'dark' })}
              className={`min-h-[38px] px-3.5 rounded-lg text-xs font-semibold cursor-pointer ${
                state.settings.theme === 'dark'
                  ? 'bg-[#1A2035] text-white shadow-xs'
                  : 'text-[#687089] dark:text-[#A5AEC8]'
              }`}
            >
              Tối
            </button>
          </div>
        </div>

        {/* Text Scale (Dynamic Type preview) */}
        <div className="flex flex-wrap items-center justify-between gap-3 pt-3 border-t border-[#202640]/6 dark:border-white/8">
          <div className="flex items-center gap-3">
            <Type size={19} />
            <span className="text-sm font-medium text-[#202640] dark:text-[#F3F5FD]">
              Cỡ chữ đọc bài
            </span>
          </div>
          <div className="inline-flex p-1 rounded-xl bg-[#EFF2FA] dark:bg-[#232A45]">
            {[
              { scale: 0.94, label: 'Nhỏ' },
              { scale: 1, label: 'Chuẩn' },
              { scale: 1.12, label: 'Lớn' },
              { scale: 1.22, label: 'Rất lớn' },
            ].map((opt) => (
              <button
                key={opt.label}
                type="button"
                onClick={() => updateSettings({ textScale: opt.scale })}
                className={`min-h-[38px] px-3 rounded-lg text-xs font-semibold cursor-pointer ${
                  state.settings.textScale === opt.scale
                    ? 'bg-white dark:bg-[#1A2035] text-[#202640] dark:text-white shadow-xs'
                    : 'text-[#687089] dark:text-[#A5AEC8]'
                }`}
              >
                {opt.label}
              </button>
            ))}
          </div>
        </div>

        {/* Audio & Reduce Motion Toggles */}
        <div className="flex items-center justify-between gap-3 pt-3 border-t border-[#202640]/6 dark:border-white/8">
          <div className="flex items-center gap-3">
            <Volume2 size={19} />
            <div>
              <div className="text-sm font-medium text-[#202640] dark:text-[#F3F5FD]">
                Đọc hướng dẫn bằng giọng nói (khi bấm)
              </div>
              <div className="text-xs text-[#687089] dark:text-[#A5AEC8]">
                Không bao giờ tự động phát âm thanh
              </div>
            </div>
          </div>
          <button
            type="button"
            role="switch"
            aria-checked={state.settings.soundEnabled}
            onClick={() => updateSettings({ soundEnabled: !state.settings.soundEnabled })}
            className={`w-12 h-7 rounded-full transition-colors p-1 cursor-pointer ${
              state.settings.soundEnabled ? 'bg-[#22A99A]' : 'bg-[#687089]/35'
            }`}
          >
            <span
              className={`block w-5 h-5 rounded-full bg-white transition-transform ${
                state.settings.soundEnabled ? 'translate-x-5' : 'translate-x-0'
              }`}
            />
          </button>
        </div>

        <div className="flex items-center justify-between gap-3 pt-3 border-t border-[#202640]/6 dark:border-white/8">
          <div>
            <div className="text-sm font-medium text-[#202640] dark:text-[#F3F5FD]">
              Giảm chuyển động (Reduce Motion)
            </div>
            <div className="text-xs text-[#687089] dark:text-[#A5AEC8]">
              Hạn chế hiệu ứng chuyển cảnh trên toàn ứng dụng
            </div>
          </div>
          <button
            type="button"
            role="switch"
            aria-checked={state.settings.reduceMotion}
            onClick={() => updateSettings({ reduceMotion: !state.settings.reduceMotion })}
            className={`w-12 h-7 rounded-full transition-colors p-1 cursor-pointer ${
              state.settings.reduceMotion ? 'bg-[#4F63E6]' : 'bg-[#687089]/35'
            }`}
          >
            <span
              className={`block w-5 h-5 rounded-full bg-white transition-transform ${
                state.settings.reduceMotion ? 'translate-x-5' : 'translate-x-0'
              }`}
            />
          </button>
        </div>
      </section>

      {/* Account Sign-in / Sign-out with Progress Merge */}
      <section className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h2 className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD]">
              Tài khoản đồng bộ (Minh họa)
            </h2>
            <p className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-0.5">
              {state.profile.role === UserRole.Student
                ? `Đang đăng nhập demo: ${state.profile.accountEmail}`
                : 'Đăng nhập giúp đồng bộ bài đã lưu và hợp nhất tiến độ từ chế độ khách.'}
            </p>
          </div>
          {state.profile.role === UserRole.Student ? (
            <PrimaryButton variant="outline" onClick={signOutToGuest}>
              <LogOut size={17} />
              <span>Đăng xuất về chế độ khách</span>
            </PrimaryButton>
          ) : (
            <PrimaryButton variant="outline" onClick={() => setShowSignInBox((v) => !v)}>
              <LogIn size={17} />
              <span>Đăng nhập demo</span>
            </PrimaryButton>
          )}
        </div>

        {showSignInBox && (
          <form
            onSubmit={handleDemoSignIn}
            className="pt-3 border-t border-[#202640]/6 dark:border-white/8 space-y-3"
          >
            <p className="text-xs text-[#687089] dark:text-[#A5AEC8]">
              Đây là luồng đăng nhập mô phỏng cục bộ (chưa kết nối máy chủ xác thực thật) để kiểm chứng chiến lược hợp nhất tiến độ Khách → Học sinh.
            </p>
            <div className="flex flex-col sm:flex-row gap-3">
              <input
                type="email"
                required
                value={demoEmail}
                onChange={(e) => setDemoEmail(e.target.value)}
                className="flex-1 min-h-[46px] px-4 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45] border border-[#202640]/12 dark:border-white/12 text-sm text-[#202640] dark:text-[#F3F5FD]"
              />
              <PrimaryButton type="submit">Xác nhận & Hợp nhất tiến độ</PrimaryButton>
            </div>
          </form>
        )}

        {mergeNotice && (
          <div className="p-3.5 rounded-2xl bg-[#22A99A]/12 text-[#146B62] dark:text-[#6EE2D4] text-xs font-medium">
            {mergeNotice}
          </div>
        )}
      </section>

      {/* Parent Section behind Parental Gate */}
      <section className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex items-start gap-3">
            <div className="w-10 h-10 rounded-2xl bg-[#4F63E6]/12 text-[#4F63E6] dark:text-[#8190F7] flex items-center justify-center shrink-0">
              <ShieldCheck size={20} />
            </div>
            <div>
              <h2 className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD]">
                Mục dành cho phụ huynh
              </h2>
              <p className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-0.5">
                Thao tác nhạy cảm, mô phỏng trạng thái mạng và thông tin pháp lý được đặt sau bước xác nhận người lớn.
              </p>
            </div>
          </div>

          {!parentUnlocked ? (
            <PrimaryButton variant="outline" onClick={() => setShowParentalGate(true)}>
              Mở khóa (Người lớn)
            </PrimaryButton>
          ) : (
            <button
              type="button"
              onClick={() => setParentUnlocked(false)}
              className="min-h-[42px] px-3.5 rounded-xl text-xs font-semibold text-[#687089] bg-[#EFF2FA] dark:bg-[#232A45] cursor-pointer"
            >
              Khóa lại
            </button>
          )}
        </div>

        {parentUnlocked && (
          <div className="pt-4 border-t border-[#202640]/8 dark:border-white/10 space-y-5">
            {/* Network State Simulator for QA acceptance checklist */}
            <div className="space-y-2">
              <div className="text-sm font-semibold text-[#202640] dark:text-[#F3F5FD]">
                Kiểm thử trạng thái dữ liệu (Chế độ mạng demo)
              </div>
              <div className="flex flex-wrap gap-2">
                {(
                  [
                    { mode: NetworkSimulationMode.Normal, label: 'Bình thường' },
                    { mode: NetworkSimulationMode.Slow, label: 'Đang tải (Skeleton)' },
                    { mode: NetworkSimulationMode.Offline, label: 'Mất mạng (Offline)' },
                    { mode: NetworkSimulationMode.Error, label: 'Lỗi kết nối (Error)' },
                  ] as const
                ).map((m) => (
                  <button
                    key={m.mode}
                    type="button"
                    onClick={() => updateSettings({ networkMode: m.mode })}
                    className={`min-h-[42px] px-3.5 rounded-xl text-xs font-semibold cursor-pointer ${
                      state.settings.networkMode === m.mode
                        ? 'bg-[#4F63E6] text-white'
                        : 'bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD]'
                    }`}
                  >
                    {m.label}
                  </button>
                ))}
              </div>
            </div>

            {/* QA Helpers & Child-safety disclosure */}
            <div className="flex flex-wrap gap-2.5">
              <button
                type="button"
                onClick={addArchivedLessonDemoToSaved}
                className="min-h-[42px] px-3.5 rounded-xl bg-[#EFF2FA] dark:bg-[#232A45] text-xs font-semibold text-[#202640] dark:text-[#F3F5FD] cursor-pointer"
              >
                Thêm bài “đã bị gỡ” vào mục Đã lưu (Kiểm thử)
              </button>
              <button
                type="button"
                onClick={reopenOnboarding}
                className="min-h-[42px] px-3.5 rounded-xl bg-[#EFF2FA] dark:bg-[#232A45] text-xs font-semibold text-[#202640] dark:text-[#F3F5FD] cursor-pointer"
              >
                Xem lại màn hình Onboarding
              </button>
              <button
                type="button"
                onClick={() =>
                  setExternalNotice(
                    'Liên kết chính sách quyền riêng tư ngoài ứng dụng sẽ chỉ được mở sau xác nhận người lớn. Trước khi phát hành App Store, cần hoàn tất đánh giá Kids Category, COPPA/quy định bảo vệ trẻ em và điều khoản nhúng YouTube.'
                  )
                }
                className="min-h-[42px] px-3.5 rounded-xl bg-[#EFF2FA] dark:bg-[#232A45] text-xs font-semibold text-[#4F63E6] dark:text-[#8190F7] cursor-pointer"
              >
                Xem lưu ý an toàn trẻ em & phát hành
              </button>
              <button
                type="button"
                onClick={resetAllLocalData}
                className="min-h-[42px] px-3.5 rounded-xl bg-rose-500/10 text-xs font-semibold text-rose-600 dark:text-rose-400 inline-flex items-center gap-1.5 cursor-pointer"
              >
                <RotateCcw size={14} />
                <span>Đặt lại dữ liệu cục bộ</span>
              </button>
            </div>

            {externalNotice && (
              <div className="p-4 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45] text-xs text-[#687089] dark:text-[#A5AEC8] leading-relaxed">
                {externalNotice}
              </div>
            )}
          </div>
        )}
      </section>

      {/* Direct iOS Source Download */}
      <section className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 flex flex-wrap items-center justify-between gap-4">
        <div>
          <h2 className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD]">
            Mã nguồn iOS Native (UIKit + XIB)
          </h2>
          <p className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-0.5">
            Tải toàn bộ thư mục ios/EducationApp dạng .zip (để build ra file .app.zip cho Appetize.io trên Xcode/macOS).
          </p>
        </div>
        <a
          href="/EducationApp-iOS.zip"
          download="EducationApp-iOS.zip"
          className="min-h-[46px] px-5 rounded-2xl bg-[#4F63E6] hover:bg-[#4254D4] text-white text-sm font-semibold inline-flex items-center gap-2 transition-colors"
        >
          <Download size={17} />
          <span>Tải EducationApp-iOS.zip</span>
        </a>
      </section>

      {showParentalGate && (
        <ParentalGateModal
          title="Xác nhận dành cho phụ huynh"
          description="Khu vực này chứa các tùy chọn cài đặt nâng cao, đặt lại dữ liệu và thông tin liên kết ngoài."
          onSuccess={() => {
            setShowParentalGate(false);
            setParentUnlocked(true);
          }}
          onCancel={() => setShowParentalGate(false)}
        />
      )}
    </div>
  );
}
