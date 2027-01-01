/**
 * On-demand Vietnamese speech synthesis helper for Grades 1–2 ("Nghe cô hướng dẫn").
 * Strictly user-triggered — NEVER autoplays audio.
 */
export function speakVietnameseGuide(
  text: string,
  enabled: boolean,
  onStateChange?: (speaking: boolean) => void
): void {
  if (!enabled || typeof window === 'undefined' || !('speechSynthesis' in window)) {
    onStateChange?.(false);
    return;
  }

  window.speechSynthesis.cancel();
  const utterance = new SpeechSynthesisUtterance(text);
  utterance.lang = 'vi-VN';
  utterance.rate = 0.94;
  utterance.pitch = 1.04;

  const voices = window.speechSynthesis.getVoices();
  const viVoice = voices.find((v) => v.lang.toLowerCase().startsWith('vi'));
  if (viVoice) {
    utterance.voice = viVoice;
  }

  utterance.onstart = () => onStateChange?.(true);
  utterance.onend = () => onStateChange?.(false);
  utterance.onerror = () => onStateChange?.(false);

  window.speechSynthesis.speak(utterance);
}

export function stopVietnameseGuide(): void {
  if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
    window.speechSynthesis.cancel();
  }
}
