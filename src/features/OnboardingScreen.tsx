import React, { useState } from 'react';
import { ArrowLeft, ArrowRight, Check, BookOpen, Sparkles, Compass } from 'lucide-react';
import { ASSETS, AVATAR_OPTIONS, GRADES, SUBJECTS } from '../data/mockCatalog';
import { PrimaryButton, SubjectIcon } from '../components/DesignSystem';
import { StudentAvatar } from '../components/StudentAvatar';
import { getGradeBand } from '../models/types';

interface OnboardingScreenProps {
  initialGradeId: number;
  initialDisplayName: string;
  initialAvatarId: string;
  initialFavorites: string[];
  onComplete: (data: {
    gradeId: number;
    displayName: string;
    avatarId: string;
    favoriteSubjectIds: string[];
  }) => void;
}

const INTRO_SLIDES = [
  {
    title: 'Học nhẹ nhàng mỗi ngày cùng cô giáo',
    subtitle:
      'Tìm đúng bài theo lớp, môn và chương. Xem bài giảng, đọc đề cương gọn gàng và tiếp tục học bất cứ lúc nào.',
    icon: BookOpen,
  },
  {
    title: 'Đề cương rõ ràng, luyện tập không áp lực',
    subtitle:
      'Không đồng hồ đếm ngược, không bảng xếp hạng gây căng thẳng. Mỗi câu hỏi đều có gợi ý thân thiện khi con cần.',
    icon: Sparkles,
  },
  {
    title: 'Khám phá ngay, không cần đăng nhập',
    subtitle:
      'Con có thể học bài công khai ngay lập tức và lưu tiến độ trên máy. Ứng dụng không yêu cầu số điện thoại hay địa chỉ.',
    icon: Compass,
  },
];

export function OnboardingScreen({
  initialGradeId,
  initialDisplayName,
  initialAvatarId,
  initialFavorites,
  onComplete,
}: OnboardingScreenProps) {
  // Steps: 0..2 = intro slides, 3 = grade, 4 = favorite subjects, 5 = avatar + optional name
  const [step, setStep] = useState(0);
  const [gradeId, setGradeId] = useState(initialGradeId);
  const [favoriteSubjectIds, setFavoriteSubjectIds] = useState<string[]>(initialFavorites);
  const [avatarId, setAvatarId] = useState(initialAvatarId);
  const [displayName, setDisplayName] = useState(initialDisplayName);

  const gradeBand = getGradeBand(gradeId);
  const availableSubjects = SUBJECTS.filter((s) => s.gradeIds.includes(gradeId));

  const toggleSubject = (id: string) => {
    setFavoriteSubjectIds((prev) =>
      prev.includes(id) ? prev.filter((x) => x !== id) : [...prev, id]
    );
  };

  const handleFinish = () => {
    onComplete({
      gradeId,
      displayName: displayName.trim() || 'Bạn nhỏ',
      avatarId,
      favoriteSubjectIds,
    });
  };

  return (
    <div className="min-h-screen bg-[#F7F8FC] dark:bg-[#111524] flex flex-col justify-between p-4 sm:p-8">
      {/* Top progress bar & quick skip */}
      <div className="max-w-3xl w-full mx-auto flex items-center justify-between gap-4">
        <div className="flex items-center gap-2">
          {step > 0 ? (
            <button
              type="button"
              onClick={() => setStep((s) => s - 1)}
              className="min-w-[44px] min-h-[44px] rounded-2xl bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 flex items-center justify-center text-[#202640] dark:text-[#F3F5FD] cursor-pointer"
              aria-label="Quay lại bước trước"
            >
              <ArrowLeft size={20} />
            </button>
          ) : (
            <span className="font-display font-bold text-lg text-[#4F63E6] dark:text-[#8190F7]">
              Học cùng cô
            </span>
          )}
        </div>

        <div className="flex items-center gap-1.5" aria-label={`Bước ${step + 1} trên 6`}>
          {[0, 1, 2, 3, 4, 5].map((i) => (
            <span
              key={i}
              className={`h-2 rounded-full transition-all duration-200 ${
                i === step
                  ? 'w-7 bg-[#4F63E6]'
                  : i < step
                  ? 'w-2 bg-[#22A99A]'
                  : 'w-2 bg-[#202640]/15 dark:bg-white/15'
              }`}
            />
          ))}
        </div>

        {step < 3 ? (
          <button
            type="button"
            onClick={() => setStep(3)}
            className="min-h-[44px] px-3 text-sm font-semibold text-[#687089] dark:text-[#A5AEC8] hover:text-[#4F63E6] cursor-pointer whitespace-nowrap"
          >
            Chọn lớp ngay
          </button>
        ) : (
          <div className="w-11" />
        )}
      </div>

      {/* Main Content Card */}
      <main className="max-w-3xl w-full mx-auto my-6">
        {step <= 2 && (
          <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-[28px] overflow-hidden shadow-sm">
            <div className="aspect-[16/9] w-full bg-[#EFF2FA] dark:bg-[#232A45] overflow-hidden">
              <img
                src={ASSETS.onboardingHero}
                alt="Bàn học gọn gàng với vở ghi chép và đồ dùng học tập"
                referrerPolicy="no-referrer"
                className="w-full h-full object-cover"
              />
            </div>
            <div className="p-6 sm:p-8 text-center">
              <div className="w-12 h-12 rounded-2xl bg-[#4F63E6]/12 text-[#4F63E6] dark:text-[#8190F7] flex items-center justify-center mx-auto mb-4">
                {React.createElement(INTRO_SLIDES[step].icon, { size: 24 })}
              </div>
              <h1 className="font-display font-bold text-2xl sm:text-3xl text-[#202640] dark:text-[#F3F5FD] leading-tight">
                {INTRO_SLIDES[step].title}
              </h1>
              <p className="text-base text-[#687089] dark:text-[#A5AEC8] mt-3 max-w-xl mx-auto leading-relaxed">
                {INTRO_SLIDES[step].subtitle}
              </p>

              <div className="mt-8 flex flex-col sm:flex-row items-center justify-center gap-3">
                <PrimaryButton
                  gradeBand={gradeBand}
                  onClick={() => setStep((s) => s + 1)}
                  className="w-full sm:w-auto min-w-[200px]"
                >
                  <span>{step === 2 ? 'Bắt đầu thiết lập' : 'Tiếp tục'}</span>
                  <ArrowRight size={18} />
                </PrimaryButton>
              </div>
            </div>
          </div>
        )}

        {step === 3 && (
          <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-[28px] p-6 sm:p-8">
            <h1 className="font-display font-bold text-2xl sm:text-3xl text-[#202640] dark:text-[#F3F5FD]">
              Con đang học lớp mấy?
            </h1>
            <p className="text-sm sm:text-base text-[#687089] dark:text-[#A5AEC8] mt-2">
              Giao diện và bài giảng sẽ tự điều chỉnh phù hợp với độ tuổi. Con có thể đổi lớp bất kỳ lúc nào mà không mất bài đã lưu.
            </p>

            <div className="grid grid-cols-2 sm:grid-cols-3 gap-3.5 mt-6">
              {GRADES.map((g) => {
                const selected = g.id === gradeId;
                return (
                  <button
                    key={g.id}
                    type="button"
                    onClick={() => setGradeId(g.id)}
                    aria-pressed={selected}
                    className={`p-4 sm:p-5 rounded-3xl text-left border-2 transition-all cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#4F63E6] ${
                      selected
                        ? 'border-[#4F63E6] bg-[#4F63E6]/8 dark:bg-[#4F63E6]/18'
                        : 'border-[#202640]/8 dark:border-white/10 bg-[#F7F8FC] dark:bg-[#232A45]/60 hover:border-[#4F63E6]/40'
                    }`}
                  >
                    <div className="flex items-center justify-between">
                      <span className="font-display font-bold text-xl text-[#202640] dark:text-[#F3F5FD]">
                        {g.label}
                      </span>
                      {selected && (
                        <span className="w-6 h-6 rounded-full bg-[#4F63E6] text-white flex items-center justify-center">
                          <Check size={14} />
                        </span>
                      )}
                    </div>
                    <p className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-1.5 leading-snug">
                      {g.subtitle}
                    </p>
                  </button>
                );
              })}
            </div>

            <div className="mt-8 flex justify-end">
              <PrimaryButton gradeBand={gradeBand} onClick={() => setStep(4)} fullWidth className="sm:w-auto sm:min-w-[200px]">
                <span>Tiếp tục</span>
                <ArrowRight size={18} />
              </PrimaryButton>
            </div>
          </div>
        )}

        {step === 4 && (
          <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-[28px] p-6 sm:p-8">
            <h1 className="font-display font-bold text-2xl sm:text-3xl text-[#202640] dark:text-[#F3F5FD]">
              Môn học con muốn ưu tiên ở Lớp {gradeId}
            </h1>
            <p className="text-sm sm:text-base text-[#687089] dark:text-[#A5AEC8] mt-2">
              Chọn một hoặc nhiều môn con yêu thích (có thể bỏ qua bước này).
            </p>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3.5 mt-6">
              {availableSubjects.map((sub) => {
                const selected = favoriteSubjectIds.includes(sub.id);
                return (
                  <button
                    key={sub.id}
                    type="button"
                    onClick={() => toggleSubject(sub.id)}
                    aria-pressed={selected}
                    className={`min-h-[68px] p-4 rounded-2xl border-2 flex items-center justify-between gap-3 transition-all cursor-pointer ${
                      selected
                        ? 'border-[#22A99A] bg-[#22A99A]/10'
                        : 'border-[#202640]/8 dark:border-white/10 bg-[#F7F8FC] dark:bg-[#232A45]/60 hover:border-[#4F63E6]/40'
                    }`}
                  >
                    <div className="flex items-center gap-3.5">
                      <div
                        className="w-11 h-11 rounded-2xl flex items-center justify-center text-white"
                        style={{ backgroundColor: sub.accentColor }}
                      >
                        <SubjectIcon name={sub.iconName} size={22} />
                      </div>
                      <span className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD]">
                        {sub.name}
                      </span>
                    </div>
                    {selected && (
                      <span className="w-6 h-6 rounded-full bg-[#22A99A] text-white flex items-center justify-center">
                        <Check size={14} />
                      </span>
                    )}
                  </button>
                );
              })}
            </div>

            <div className="mt-8 flex justify-end">
              <PrimaryButton gradeBand={gradeBand} onClick={() => setStep(5)} fullWidth className="sm:w-auto sm:min-w-[200px]">
                <span>Tiếp tục</span>
                <ArrowRight size={18} />
              </PrimaryButton>
            </div>
          </div>
        )}

        {step === 5 && (
          <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-[28px] p-6 sm:p-8">
            <h1 className="font-display font-bold text-2xl sm:text-3xl text-[#202640] dark:text-[#F3F5FD]">
              Chọn hình đại diện của con
            </h1>
            <p className="text-sm sm:text-base text-[#687089] dark:text-[#A5AEC8] mt-2">
              Tên hiển thị là tùy chọn. Ứng dụng không thu thập số điện thoại, ngày sinh hay địa chỉ của trẻ.
            </p>

            <div className="grid grid-cols-3 sm:grid-cols-6 gap-3 mt-6">
              {AVATAR_OPTIONS.map((av) => {
                const selected = av.id === avatarId;
                return (
                  <button
                    key={av.id}
                    type="button"
                    onClick={() => setAvatarId(av.id)}
                    aria-pressed={selected}
                    className={`p-3 rounded-2xl border-2 flex flex-col items-center gap-2 transition-all cursor-pointer ${
                      selected
                        ? 'border-[#4F63E6] bg-[#4F63E6]/10'
                        : 'border-transparent bg-[#F7F8FC] dark:bg-[#232A45]/60 hover:border-[#4F63E6]/30'
                    }`}
                  >
                    <StudentAvatar avatarId={av.id} size={52} />
                    <span className="text-xs font-medium text-[#202640] dark:text-[#F3F5FD] text-center leading-tight">
                      {av.label}
                    </span>
                  </button>
                );
              })}
            </div>

            <div className="mt-6">
              <label
                htmlFor="onboarding-display-name"
                className="block text-sm font-semibold text-[#202640] dark:text-[#F3F5FD] mb-2"
              >
                Tên gọi thân mật (không bắt buộc)
              </label>
              <input
                id="onboarding-display-name"
                type="text"
                maxLength={24}
                value={displayName}
                onChange={(e) => setDisplayName(e.target.value)}
                placeholder="Ví dụ: Minh An, Bé Bông..."
                className="w-full min-h-[50px] px-4 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45] border border-[#202640]/12 dark:border-white/12 text-[#202640] dark:text-[#F3F5FD] placeholder:text-[#687089] focus:outline-none focus:ring-2 focus:ring-[#4F63E6]"
              />
            </div>

            <div className="mt-8 flex flex-col sm:flex-row items-center justify-between gap-4">
              <span className="text-xs text-[#687089] dark:text-[#A5AEC8]">
                Chế độ khách: Xem ngay tất cả bài công khai không cần đăng nhập.
              </span>
              <PrimaryButton gradeBand={gradeBand} onClick={handleFinish} fullWidth className="sm:w-auto sm:min-w-[220px]">
                <span>Vào học ngay</span>
                <ArrowRight size={18} />
              </PrimaryButton>
            </div>
          </div>
        )}
      </main>

      <footer className="max-w-3xl w-full mx-auto text-center text-xs text-[#687089] dark:text-[#A5AEC8]">
        Học cùng cô · Dữ liệu bài giảng minh họa phục vụ bản demo học sinh lớp 1 đến lớp 6
      </footer>
    </div>
  );
}
