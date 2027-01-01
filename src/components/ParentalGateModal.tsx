import React, { useMemo, useState } from 'react';
import { ShieldCheck, X } from 'lucide-react';
import { PrimaryButton } from './DesignSystem';

interface ParentalGateModalProps {
  title: string;
  description: string;
  onSuccess: () => void;
  onCancel: () => void;
}

/**
 * Adult verification gate protecting parent-only settings, external links,
 * and destructive actions for younger children.
 */
export function ParentalGateModal({
  title,
  description,
  onSuccess,
  onCancel,
}: ParentalGateModalProps) {
  const challenge = useMemo(() => {
    const a = 6 + Math.floor(Math.random() * 4); // 6..9
    const b = 4 + Math.floor(Math.random() * 5); // 4..8
    return { a, b, answer: a * b };
  }, []);

  const [input, setInput] = useState('');
  const [error, setError] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (Number(input.trim()) === challenge.answer) {
      onSuccess();
    } else {
      setError(true);
    }
  };

  return (
    <div
      className="fixed inset-0 z-50 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4"
      role="dialog"
      aria-modal="true"
      aria-label="Xác nhận dành cho phụ huynh"
    >
      <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 rounded-3xl max-w-md w-full p-6 space-y-5 shadow-2xl">
        <div className="flex items-start justify-between gap-3">
          <div className="flex items-center gap-3">
            <div className="w-11 h-11 rounded-2xl bg-[#4F63E6]/12 text-[#4F63E6] dark:text-[#8190F7] flex items-center justify-center shrink-0">
              <ShieldCheck size={22} />
            </div>
            <div>
              <div className="text-xs font-semibold text-[#4F63E6] dark:text-[#8190F7]">
                Khu vực dành cho người lớn
              </div>
              <h2 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
                {title}
              </h2>
            </div>
          </div>
          <button
            type="button"
            onClick={onCancel}
            className="min-w-[44px] min-h-[44px] rounded-xl flex items-center justify-center text-[#687089] hover:bg-[#EFF2FA] dark:hover:bg-[#232A45] cursor-pointer"
            aria-label="Đóng"
          >
            <X size={20} />
          </button>
        </div>

        <p className="text-sm text-[#687089] dark:text-[#A5AEC8] leading-relaxed">{description}</p>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="p-4 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45] text-center">
            <div className="text-xs text-[#687089] dark:text-[#A5AEC8]">
              Vui lòng nhập kết quả phép tính sau:
            </div>
            <div className="font-display font-bold text-2xl text-[#202640] dark:text-[#F3F5FD] mt-1 tabular-nums">
              {challenge.a} × {challenge.b} = ?
            </div>
          </div>

          <input
            type="number"
            inputMode="numeric"
            value={input}
            onChange={(e) => {
              setInput(e.target.value);
              setError(false);
            }}
            placeholder="Nhập đáp số"
            autoFocus
            className="w-full min-h-[48px] px-4 rounded-2xl bg-[#F7F8FC] dark:bg-[#232A45] border border-[#202640]/12 dark:border-white/12 text-center font-bold text-lg text-[#202640] dark:text-[#F3F5FD] focus:outline-none focus:ring-2 focus:ring-[#4F63E6]"
          />

          {error && (
            <p className="text-xs font-semibold text-rose-600 dark:text-rose-400 text-center">
              Kết quả chưa chính xác. Vui lòng thử lại.
            </p>
          )}

          <div className="flex items-center justify-end gap-2 pt-1">
            <PrimaryButton variant="outline" onClick={onCancel}>
              Hủy
            </PrimaryButton>
            <PrimaryButton type="submit">Xác nhận</PrimaryButton>
          </div>
        </form>
      </div>
    </div>
  );
}
