import React, { useState } from 'react';
import { Check, Download, X } from 'lucide-react';
import { PDFPageContent } from '../models/types';
import { triggerPdfFileDownload } from '../services/pdfBuilder';

export interface DocumentViewerItem {
  id: string;
  title: string;
  mimeType: string;
  fileSize: string;
  allowDownload: boolean;
  pages?: PDFPageContent[];
}

interface DocumentReaderModalProps {
  doc: DocumentViewerItem;
  isDownloaded: boolean;
  onDownload: () => void;
  onClose: () => void;
}

/**
 * Modal xem nhanh tài liệu / PDF đính kèm theo phong cách Stitch.
 * Cho phép tải về máy nếu giáo viên bật quyền cho phép tải.
 */
export function DocumentReaderModal({
  doc,
  isDownloaded,
  onDownload,
  onClose,
}: DocumentReaderModalProps) {
  const [pageIdx, setPageIdx] = useState(0);
  const pages = doc.pages || [];
  const currentPage = pages[pageIdx];
  const isPdf = doc.mimeType === 'application/pdf';

  const handleDownload = () => {
    if (!doc.allowDownload) return;
    onDownload();
    if (isPdf) {
      triggerPdfFileDownload(doc.id, doc.title, pages);
    }
  };

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-label={`Xem tài liệu: ${doc.title}`}
      className="fixed inset-0 z-50 bg-[#27293F]/45 flex items-end sm:items-center justify-center p-4"
    >
      <div className="w-full max-w-md rounded-[24px] bg-white dark:bg-[#1C1F33] p-5 flex flex-col gap-4 max-h-[85vh] overflow-y-auto">
        <div className="flex items-start justify-between gap-3">
          <div className="min-w-0">
            <h3 className="font-display font-bold text-[17px] text-[#27293F] dark:text-[#F4F4F8]">
              {doc.title}
            </h3>
            <p className="text-[12px] font-semibold text-[#5A5D72] dark:text-[#A7ABBE] mt-0.5">
              {isPdf ? 'PDF' : 'Tài liệu'} · {doc.fileSize}
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label="Đóng"
            className="w-8 h-8 rounded-full bg-[#F2F2F4] dark:bg-[#23263B] inline-flex items-center justify-center text-[#27293F] dark:text-[#F4F4F8] shrink-0 cursor-pointer"
          >
            <X size={16} />
          </button>
        </div>

        {/* Nội dung trang PDF */}
        {currentPage ? (
          <div className="space-y-3 text-[14px] leading-relaxed text-[#27293F] dark:text-[#F4F4F8]">
            <h4 className="font-display font-bold text-[15px]">{currentPage.heading}</h4>
            {currentPage.paragraphs.map((p, i) => (
              <p key={i} className="text-[#5A5D72] dark:text-[#A7ABBE]">
                {p}
              </p>
            ))}
            {currentPage.callout && (
              <div className="border-l-2 border-[#27293F] dark:border-[#F5B7B8] pl-3 py-1 text-[13px] font-medium">
                {currentPage.callout}
              </div>
            )}
          </div>
        ) : (
          <p className="text-[14px] text-[#5A5D72] dark:text-[#A7ABBE]">
            Tài liệu minh họa chưa có nội dung xem trước chi tiết.
          </p>
        )}

        {pages.length > 1 && (
          <div className="flex items-center justify-between text-[12px] text-[#5A5D72]">
            <button
              type="button"
              disabled={pageIdx === 0}
              onClick={() => setPageIdx((i) => Math.max(0, i - 1))}
              className="px-3 py-1.5 rounded-full bg-[#F2F2F4] disabled:opacity-40 cursor-pointer"
            >
              Trang trước
            </button>
            <span className="tabular-nums font-semibold">
              {pageIdx + 1} / {pages.length}
            </span>
            <button
              type="button"
              disabled={pageIdx >= pages.length - 1}
              onClick={() => setPageIdx((i) => Math.min(pages.length - 1, i + 1))}
              className="px-3 py-1.5 rounded-full bg-[#F2F2F4] disabled:opacity-40 cursor-pointer"
            >
              Trang sau
            </button>
          </div>
        )}

        <div className="flex items-center gap-2.5 pt-1">
          {doc.allowDownload && (
            <button
              type="button"
              onClick={handleDownload}
              className="inline-flex items-center justify-center gap-1.5 rounded-full bg-[#FCECEE] dark:bg-[#34252C] text-[#27293F] dark:text-[#F5B7B8] px-4 py-2.5 font-display font-semibold text-[13px] cursor-pointer"
            >
              {isDownloaded ? <Check size={15} /> : <Download size={15} />}
              <span>{isDownloaded ? 'Đã lưu' : 'Tải PDF'}</span>
            </button>
          )}
          <button
            type="button"
            onClick={onClose}
            className="flex-1 rounded-full bg-[#27293F] dark:bg-[#F5B7B8] text-white dark:text-[#27293F] py-2.5 font-display font-semibold text-[13px] cursor-pointer"
          >
            Đã hiểu
          </button>
        </div>
      </div>
    </div>
  );
}
