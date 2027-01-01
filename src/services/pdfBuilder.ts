import { PDFPageContent } from '../models/types';

/**
 * Generates a valid minimal PDF 1.4 binary file in the browser so downloaded documents
 * are real, openable PDF files (ASCII-normalized for standard Helvetica PDF encoding).
 */
function stripDiacriticsForPdfBaseFont(text: string): string {
  return text
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')
    .replace(/Đ/g, 'D')
    .replace(/[()\\]/g, '\\$&')
    .replace(/[^\x20-\x7E]/g, ' ');
}

export function buildDownloadablePdfBlob(title: string, pages: PDFPageContent[]): Blob {
  const safePages =
    pages.length > 0
      ? pages
      : [
          {
            pageNumber: 1,
            heading: title,
            paragraphs: ['Tai lieu minh hoa tu ung dung Hoc cung co.'],
          },
        ];

  const objects: string[] = [];
  // 1: Catalog, 2: Pages, 3: Font
  const pageObjNums: number[] = [];
  const contentObjNums: number[] = [];

  let nextId = 4;
  for (let i = 0; i < safePages.length; i++) {
    pageObjNums.push(nextId++);
    contentObjNums.push(nextId++);
  }

  objects.push(`1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n`);
  objects.push(
    `2 0 obj\n<< /Type /Pages /Kids [${pageObjNums.map((n) => `${n} 0 R`).join(' ')}] /Count ${safePages.length} >>\nendobj\n`
  );
  objects.push(`3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n`);

  safePages.forEach((p, idx) => {
    const pageNum = pageObjNums[idx];
    const contentNum = contentObjNums[idx];

    const lines: string[] = [];
    lines.push('BT');
    lines.push('/F1 15 Tf');
    lines.push('50 760 Td');
    lines.push(`(${stripDiacriticsForPdfBaseFont(p.heading)}) Tj`);
    lines.push('/F1 11 Tf');
    lines.push('0 -28 Td');
    for (const para of p.paragraphs) {
      const clean = stripDiacriticsForPdfBaseFont(para);
      // Wrap at ~78 chars
      for (let pos = 0; pos < clean.length; pos += 78) {
        lines.push(`(${clean.slice(pos, pos + 78)}) Tj`);
        lines.push('0 -18 Td');
      }
      lines.push('0 -8 Td');
    }
    if (p.callout) {
      lines.push('0 -10 Td');
      lines.push(`(Ghi chu: ${stripDiacriticsForPdfBaseFont(p.callout).slice(0, 74)}) Tj`);
    }
    lines.push('ET');
    const stream = lines.join('\n');

    objects.push(
      `${pageNum} 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 3 0 R >> >> /Contents ${contentNum} 0 R >>\nendobj\n`
    );
    objects.push(
      `${contentNum} 0 obj\n<< /Length ${stream.length} >>\nstream\n${stream}\nendstream\nendobj\n`
    );
  });

  let pdf = '%PDF-1.4\n';
  const offsets: number[] = [0];
  for (const obj of objects) {
    offsets.push(pdf.length);
    pdf += obj;
  }

  const xrefStart = pdf.length;
  pdf += `xref\n0 ${objects.length + 1}\n`;
  pdf += '0000000000 65535 f \n';
  for (let i = 1; i < offsets.length; i++) {
    pdf += `${String(offsets[i]).padStart(10, '0')} 00000 n \n`;
  }
  pdf += `trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n${xrefStart}\n%%EOF`;

  return new Blob([pdf], { type: 'application/pdf' });
}

export function triggerPdfFileDownload(filename: string, title: string, pages: PDFPageContent[]) {
  const blob = buildDownloadablePdfBlob(title, pages);
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename.endsWith('.pdf') ? filename : `${filename}.pdf`;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}
