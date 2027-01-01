import React, { useState } from 'react';
import { AlertCircle, ArrowLeft, CheckCircle2, Clock, KeyRound, Users } from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { STUDY_GROUPS, TEACHERS } from '../data/mockCatalog';
import { StudyGroup } from '../models/types';
import { PrimaryButton } from '../components/DesignSystem';

export function JoinGroupScreen() {
  const { state, popRoute, joinGroup, openExploreWithFilter } = useAppState();
  const [code, setCode] = useState('');
  const [lookupState, setLookupState] = useState<
    | { kind: 'idle' }
    | { kind: 'invalid' }
    | { kind: 'expired'; group: StudyGroup }
    | { kind: 'already_joined'; group: StudyGroup }
    | { kind: 'preview'; group: StudyGroup }
    | { kind: 'joined_success'; group: StudyGroup }
  >({ kind: 'idle' });

  const handleLookup = (e: React.FormEvent) => {
    e.preventDefault();
    const normalized = code.trim().toUpperCase();
    if (!normalized) return;

    const match = STUDY_GROUPS.find((g) => g.inviteCode.toUpperCase() === normalized);
    if (!match) {
      setLookupState({ kind: 'invalid' });
      return;
    }
    if (match.isExpired) {
      setLookupState({ kind: 'expired', group: match });
      return;
    }
    if (state.joinedGroupIds.includes(match.id)) {
      setLookupState({ kind: 'already_joined', group: match });
      return;
    }
    setLookupState({ kind: 'preview', group: match });
  };

  const handleConfirmJoin = (group: StudyGroup) => {
    joinGroup(group.id);
    setLookupState({ kind: 'joined_success', group });
  };

  const previewTeacher =
    lookupState.kind === 'preview' ||
    lookupState.kind === 'already_joined' ||
    lookupState.kind === 'joined_success'
      ? TEACHERS.find((t) => t.id === lookupState.group.teacherId)
      : undefined;

  return (
    <div className="max-w-2xl mx-auto space-y-6 pb-8">
      <div className="flex items-center gap-3">
        <button
          type="button"
          onClick={popRoute}
          className="min-w-[44px] min-h-[44px] rounded-2xl bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 flex items-center justify-center text-[#202640] dark:text-[#F3F5FD] cursor-pointer"
          aria-label="Quay lại"
        >
          <ArrowLeft size={20} />
        </button>
        <div>
          <h1 className="font-display font-bold text-xl text-[#202640] dark:text-[#F3F5FD]">
            Tham gia nhóm học của cô
          </h1>
          <div className="text-xs text-[#687089] dark:text-[#A5AEC8]">
            Luồng demo mô phỏng cục bộ (sẵn sàng nối API POST /me/groups/join)
          </div>
        </div>
      </div>

      {/* Invite code input card */}
      <form
        onSubmit={handleLookup}
        className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 space-y-4"
      >
        <div className="flex items-start gap-3">
          <div className="w-11 h-11 rounded-2xl bg-[#4F63E6]/12 text-[#4F63E6] dark:text-[#8190F7] flex items-center justify-center shrink-0">
            <KeyRound size={22} />
          </div>
          <div>
            <h2 className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD]">
              Nhập mã mời từ giáo viên
            </h2>
            <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-0.5">
              Sau khi tham gia, các bài giảng và phiếu ôn tập riêng của nhóm sẽ tự động xuất hiện.
            </p>
          </div>
        </div>

        <div className="flex flex-col sm:flex-row gap-3">
          <input
            type="text"
            value={code}
            onChange={(e) => {
              setCode(e.target.value.toUpperCase());
              if (lookupState.kind !== 'idle') setLookupState({ kind: 'idle' });
            }}
            placeholder="Ví dụ: CLASS3A-2026"
            className="flex-1 min-h-[50px] px-4 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45] border border-[#202640]/12 dark:border-white/12 font-mono font-bold tracking-wider uppercase text-[#202640] dark:text-[#F3F5FD] focus:outline-none focus:ring-2 focus:ring-[#4F63E6]"
          />
          <PrimaryButton type="submit" disabled={!code.trim()}>
            Kiểm tra mã
          </PrimaryButton>
        </div>

        {/* Helpful demo codes for testing all states */}
        <div className="pt-2 border-t border-[#202640]/6 dark:border-white/8 text-xs text-[#687089] dark:text-[#A5AEC8] space-y-1.5">
          <div className="font-semibold text-[#202640] dark:text-[#F3F5FD]">
            Mã minh họa để kiểm tra nhanh các trạng thái:
          </div>
          <div className="flex flex-wrap gap-2">
            {['CLASS3A-2026', 'MATH5-2026', 'EXPIRED-2025'].map((sample) => (
              <button
                key={sample}
                type="button"
                onClick={() => setCode(sample)}
                className="px-3 py-1.5 rounded-xl bg-[#EFF2FA] dark:bg-[#232A45] font-mono text-xs font-semibold text-[#4F63E6] dark:text-[#8190F7] hover:bg-[#4F63E6]/15 cursor-pointer"
              >
                {sample}
              </button>
            ))}
          </div>
        </div>
      </form>

      {/* States */}
      {lookupState.kind === 'invalid' && (
        <div className="bg-rose-500/10 border border-rose-500/30 rounded-3xl p-5 flex items-start gap-3 text-rose-800 dark:text-rose-200">
          <AlertCircle size={22} className="shrink-0 mt-0.5" />
          <div>
            <div className="font-bold text-sm">Mã mời không hợp lệ</div>
            <p className="text-sm mt-1">
              Không tìm thấy nhóm học nào ứng với mã vừa nhập. Hãy kiểm tra lại chữ cái, dấu gạch ngang hoặc hỏi lại cô giáo nhé.
            </p>
          </div>
        </div>
      )}

      {lookupState.kind === 'expired' && (
        <div className="bg-[#FFF9EA] dark:bg-[#2A251A] border border-[#FFCB66]/45 rounded-3xl p-5 flex items-start gap-3 text-[#8C5A08] dark:text-[#FFE3A6]">
          <Clock size={22} className="shrink-0 mt-0.5" />
          <div>
            <div className="font-bold text-sm">Mã mời đã hết hạn</div>
            <p className="text-sm mt-1">
              Nhóm “{lookupState.group.name}” đã đóng nhận thêm thành viên. Vui lòng xin giáo viên mã mới nếu lớp vẫn đang học.
            </p>
          </div>
        </div>
      )}

      {lookupState.kind === 'already_joined' && (
        <div className="bg-[#22A99A]/12 border border-[#22A99A]/35 rounded-3xl p-5 flex items-start gap-3 text-[#146B62] dark:text-[#6EE2D4]">
          <CheckCircle2 size={22} className="shrink-0 mt-0.5" />
          <div>
            <div className="font-bold text-sm">Con đã là thành viên của nhóm này rồi</div>
            <p className="text-sm mt-1">
              Nhóm “{lookupState.group.name}” đã được mở khóa trong tài khoản của con.
            </p>
          </div>
        </div>
      )}

      {lookupState.kind === 'preview' && (
        <div className="bg-white dark:bg-[#1A2035] border-2 border-[#4F63E6]/35 rounded-3xl p-6 space-y-4">
          <div className="text-xs font-semibold text-[#4F63E6] dark:text-[#8190F7]">
            Xác nhận thông tin nhóm trước khi tham gia
          </div>
          <div className="flex items-start gap-4">
            {previewTeacher && (
              <img
                src={previewTeacher.avatarURL}
                alt={previewTeacher.name}
                referrerPolicy="no-referrer"
                className="w-16 h-16 rounded-2xl object-cover shrink-0"
              />
            )}
            <div>
              <h3 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
                {lookupState.group.name}
              </h3>
              <div className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-0.5">
                Giáo viên: {previewTeacher?.name} · Lớp {lookupState.group.gradeId}
              </div>
              <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-2 leading-relaxed">
                {lookupState.group.description}
              </p>
            </div>
          </div>

          <div className="pt-2 flex items-center justify-end gap-3">
            <PrimaryButton variant="outline" onClick={() => setLookupState({ kind: 'idle' })}>
              Hủy
            </PrimaryButton>
            <PrimaryButton onClick={() => handleConfirmJoin(lookupState.group)}>
              <Users size={18} />
              <span>Xác nhận tham gia nhóm</span>
            </PrimaryButton>
          </div>
        </div>
      )}

      {lookupState.kind === 'joined_success' && (
        <div className="bg-white dark:bg-[#1A2035] border border-[#22A99A]/45 rounded-3xl p-6 space-y-4 text-center">
          <div className="w-14 h-14 rounded-2xl bg-[#22A99A]/15 text-[#22A99A] flex items-center justify-center mx-auto">
            <CheckCircle2 size={30} />
          </div>
          <div>
            <h3 className="font-display font-bold text-xl text-[#202640] dark:text-[#F3F5FD]">
              Đã tham gia {lookupState.group.name}!
            </h3>
            <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-1.5">
              Các bài giảng và tài liệu riêng dành cho nhóm đã xuất hiện ngay trong Trang chủ và Khám phá.
            </p>
          </div>
          <div className="flex justify-center gap-3 pt-1">
            <PrimaryButton
              variant="secondary"
              onClick={() =>
                openExploreWithFilter({
                  gradeId: lookupState.group.gradeId,
                  teacherId: lookupState.group.teacherId,
                  segment: 'lessons',
                })
              }
            >
              Xem bài giảng của nhóm ngay
            </PrimaryButton>
          </div>
        </div>
      )}
    </div>
  );
}
