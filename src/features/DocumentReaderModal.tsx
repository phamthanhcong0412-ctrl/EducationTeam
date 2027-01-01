import React, { useState } from 'react';
import {
  AlertCircle,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  Download,
  FileWarning,
  WifiOff,
  X,
  ZoomIn,
  ZoomOut,
} from 'lucide-react';
import { PDFPageContent } from '../models/types';
import { PrimaryButton } from '../components/DesignSystem';
import { triggerPdfFileDownload } from '../services/pdfBuilder';

export interface DocumentViewerItem {
  id: string;
  title: string;
  mimeType: string;
  fileSize: string;
  allowDownload: boolean;
  isBrokenDemo?: boolean;
  pages?: PDFPageContent[];
}

interface DocumentReaderModalProps {
  doc: DocumentViewerItem;
  isDownloaded: boolean;
  isOffline: boolean;
  onDownload: () => void;
  onClose: () => void;
}

export function DocumentReaderModal({
  doc,
  isDownloaded,
  isOffline,
  onDownload,
  onClose,
}: DocumentReaderModalProps) {
  const [pageIdx, setPageIdx] = useState(0);
  const [zoom, setZoom] = useState(100);
  const [downloadFeedback, setDownloadFeedback] = useState<string | null>(null);

  const isPdf = doc.mimeType === 'application/pdf';
  const pages = doc.pages || [];
  const currentPage = pages[pageIdx];

  const handleSaveOfflineAndFile = () => {
    if (!doc.allowDownload) return;
    if (isOffline && !isDownloaded) return;
    onDownload();
    if (isPdf && !doc.isBrokenDemo) {
      triggerPdfFileDownload(doc.id, doc.title, pages);
    }
    setDownloadFeedback('Đã lưu vào mục Đã tải (đọc được ngay cả khi ngoại tuyến).');
    setTimeout(() => setDownloadFeedback(null), 3500);
  };

  return (
    <div
      className="fixed inset-0 z-50 bg-black/55 backdrop-blur-xs flex items-center justify-center p-0 sm:p-4"
      role="dialog"
      aria-modal="true"
      aria-label={`Trình đọc tài liệu: ${doc.title}`}
    >
      <div className="bg-[#F7F8FC] dark:bg-[#111524] w-full h-full sm:h-[90vh] sm:max-w-4xl sm:rounded-3xl flex flex-col overflow-hidden shadow-2xl border border-[#202640]/10 dark:border-white/10">
        {/* Top bar */}
        <header className="px-4 py-3 bg-white dark:bg-[#1A2035] border-b border-[#202640]/8 dark:border-white/10 flex items-center justify-between gap-3">
          <div className="min-w-0">
            <h2 className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD] truncate">
              {doc.title}
            </h2>
            <div className="text-xs text-[#687089] dark:text-[#A5AEC8] flex items-center gap-1.5">
              <span>{isPdf ? 'PDF' : 'Word (.docx)'}</span>
              <span aria-hidden="true">·</span>
              <span className="tabular-nums">{doc.fileSize}</span>
              {isDownloaded && (
                <>
                  <span aria-hidden="true">·</span>
                  <span className="text-[#177A6F] dark:text-[#4AD6C6] font-medium">
                    Có sẵn offline
                  </span>
                </>
              )}
            </div>
          </div>

          <div className="flex items-center gap-2 shrink-0">
            {doc.allowDownload && !doc.isBrokenDemo && (
              <button
                type="button"
                disabled={isOffline && !isDownloaded}
                onClick={handleSaveOfflineAndFile}
                className={`min-h-[42px] px-3.5 rounded-xl text-xs sm:text-sm font-semibold inline-flex items-center gap-1.5 cursor-pointer disabled:opacity-45 ${
                  isDownloaded
                    ? 'bg-[#22A99A]/15 text-[#177A6F] dark:text-[#4AD6C6]'
                    : 'bg-[#4F63E6] text-white hover:bg-[#3F52D6]'
                }`}
              >
                {isDownloaded ? <CheckCircle2 size={16} /> : <Download size={16} />}
                <span>{isDownloaded ? 'Tải lại PDF' : 'Tải tài liệu'}</span>
              </button>
            )}
            <button
              type="button"
              onClick={onClose}
              className="min-w-[44px] min-h-[44px] rounded-xl flex items-center justify-center text-[#202640] dark:text-[#F3F5FD] hover:bg-[#EFF2FA] dark:hover:bg-[#232A45] cursor-pointer"
              aria-label="Đóng trình đọc tài liệu"
            >
              <X size={20} />
            </button>
          </div>
        </header>

        {downloadFeedback && (
          <div className="px-4 py-2.5 bg-[#22A99A]/15 text-[#177A6F] dark:text-[#4AD6C6] text-xs font-semibold text-center">
            {downloadFeedback}
          </div>
        )}

        {/* Body */}
        <div className="flex-1 overflow-auto p-4 sm:p-6 flex items-start justify-center">
          {doc.isBrokenDemo ? (
            <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 rounded-3xl p-8 max-w-md text-center my-auto">
              <div className="w-14 h-14 rounded-2xl bg-rose-500/12 text-rose-600 dark:text-rose-400 flex items-center justify-center mx-auto mb-4">
                <AlertCircle size={28} />
              </div>
              <h3 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
                Không thể mở tệp tài liệu
              </h3>
              <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-2 leading-relaxed">
                Tệp PDF mẫu này bị lỗi cấu trúc hoặc đường dẫn không còn hợp lệ (trạng thái minh họa để kiểm tra khả năng xử lý lỗi tài liệu).
              </p>
              <div className="mt-5">
                <PrimaryButton variant="outline" onClick={onClose}>
                  Đóng lại
                </PrimaryButton>
              </div>
            </div>
          ) : isOffline && !isDownloaded ? (
            <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 rounded-3xl p-8 max-w-md text-center my-auto">
              <div className="w-14 h-14 rounded-2xl bg-[#FFCB66]/25 text-[#9B6106] dark:text-[#FFCB66] flex items-center justify-center mx-auto mb-4">
                <WifiOff size={28} />
              </div>
              <h3 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
                Cần kết nối mạng để mở tài liệu này
              </h3>
              <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-2 leading-relaxed">
                Tài liệu này chưa được tải về thiết bị. Khi có mạng trở lại, hãy bấm “Tải tài liệu” để có thể đọc bất kỳ lúc nào không cần Internet.
              </p>
              <div className="mt-5">
                <PrimaryButton variant="outline" onClick={onClose}>
                  Đã hiểu
                </PrimaryButton>
              </div>
            </div>
          ) : !isPdf ? (
            <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 rounded-3xl p-8 max-w-md text-center my-auto">
              <div className="w-14 h-14 rounded-2xl bg-[#FFCB66]/25 text-[#9B6106] dark:text-[#FFCB66] flex items-center justify-center mx-auto mb-4">
                <FileWarning size={28} />
              </div>
              <h3 className="font-display font-bold text-lg text-[#202640] dark:text-[#F3F5FD]">
                Định dạng Word (.docx) chưa hỗ trợ xem trực tiếp
              </h3>
              <p className="text-sm text-[#687089] dark:text-[#A5AEC8] mt-2 leading-relaxed">
                Trên iOS, ứng dụng sẽ chuyển tệp Word qua QuickLook hoặc bảng chia sẻ hệ thống (UIActivityViewController) để mở bằng ứng dụng đọc tài liệu phù hợp.
              </p>
              {doc.allowDownload && (
                <div className="mt-5">
                  <PrimaryButton onClick={handleSaveOfflineAndFile}>
                    <Download size={18} />
                    <span>Lưu đánh dấu vào mục Đã tải</span>
                  </PrimaryButton>
                </div>
              )}
            </div>
          ) : currentPage ? (
            /* Native-feeling PDF page canvas with real zoom scaling */
            <div
              style={{
                width: `${Math.round(680 * (zoom / 100))}px`,
                maxWidth: zoom <= 100 ? '100%' : 'none',
              }}
              className="bg-white text-[#202640] rounded-2xl shadow-md border border-[#202640]/10 p-6 sm:p-10 transition-all duration-150 shrink-0"
            >
              <div className="flex items-center justify-between pb-4 border-b border-[#202640]/10 text-xs text-[#687089]">
                <span className="font-semibold text-[#4F63E6]">Học cùng cô · Tài liệu PDF</span>
                <span className="tabular-nums">
                  Trang {currentPage.pageNumber} / {pages.length}
                </span>
              </div>

              <h3
                style={{ fontSize: `${Math.round(19 * (zoom / 100))}px` }}
                className="font-display font-bold text-[#202640] mt-6 leading-snug"
              >
                {currentPage.heading}
              </h3>

              <div className="mt-5 space-y-4">
                {currentPage.paragraphs.map((p, i) => (
                  <p
                    key={i}
                    style={{ fontSize: `${Math.round(15 * (zoom / 100))}px` }}
                    className="text-[#202640]/90 leading-relaxed"
                  >
                    {p}
                  </p>
                ))}
              </div>

              {currentPage.callout && (
                <div className="mt-6 p-4 rounded-2xl bg-[#F7F8FC] border border-[#4F63E6]/20 text-sm text-[#202640]">
                  {currentPage.callout}
                </div>
              )}

              <div className="mt-10 pt-4 border-t border-[#202640]/8 text-[11px] text-[#687089] flex items-center justify-between">
                <span>Nội dung minh họa phục vụ ôn tập cùng giáo viên</span>
                <span className="tabular-nums">Zoom {zoom}%</span>
              </div>
            </div>
          ) : (
            <div className="text-sm text-[#687089] my-auto">Không có trang tài liệu để hiển thị.</div>
          )}
        </div>

        {/* Bottom PDF Controls (Page switcher & Zoom) */}
        {isPdf && !doc.isBrokenDemo && !(isOffline && !isDownloaded) && pages.length > 0 && (
          <footer className="px-4 py-3 bg-white dark:bg-[#1A2035] border-t border-[#202640]/8 dark:border-white/10 flex flex-wrap items-center justify-between gap-3">
            <div className="flex items-center gap-2">
              <button
                type="button"
                disabled={pageIdx <= 0}
                onClick={() => setPageIdx((p) => Math.max(0, p - 1))}
                className="min-w-[44px] min-h-[44px] rounded-xl bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD] flex items-center justify-center disabled:opacity-40 cursor-pointer"
                aria-label="Trang trước"
              >
                <ChevronLeft size={20} />
              </button>
              <span className="text-sm font-semibold tabular-nums text-[#202640] dark:text-[#F3F5FD] px-2">
                Trang {pageIdx + 1} / {pages.length}
              </span>
              <button
                type="button"
                disabled={pageIdx >= pages.length - 1}
                onClick={() => setPageIdx((p) => Math.min(pages.length - 1, p + 1))}
                className="min-w-[44px] min-h-[44px] rounded-xl bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD] flex items-center justify-center disabled:opacity-40 cursor-pointer"
                aria-label="Trang tiếp theo"
              >
                <ChevronRight size={20} />
              </button>
            </div>

            <div className="flex items-center gap-2">
              <button
                type="button"
                disabled={zoom <= 75}
                onClick={() => setZoom((z) => Math.max(75, z - 25))}
                className="min-w-[44px] min-h-[44px] rounded-xl bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD] flex items-center justify-center disabled:opacity-40 cursor-pointer"
                aria-label="Thu nhỏ"
              >
                <ZoomOut size={18} />
              </button>
              <span className="text-sm font-semibold tabular-nums text-[#202640] dark:text-[#F3F5FD] min-w-[52px] text-center">
                {zoom}%
              </span>
              <button
                type="button"
                disabled={zoom >= 175}
                onClick={() => setZoom((z) => Math.min(175, z + 25))}
                className="min-w-[44px] min-h-[44px] rounded-xl bg-[#EFF2FA] dark:bg-[#232A45] text-[#202640] dark:text-[#F3F5FD] flex items-center justify-center disabled:opacity-40 cursor-pointer"
                aria-label="Phóng to"
              >
                <ZoomIn size={18} />
              </button>
            </div>
          </footer>
        )}
      </div>
    </div>
  );
}
