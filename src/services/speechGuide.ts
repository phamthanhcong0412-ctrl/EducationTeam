/**
 * On-demand speech synthesis helper for Grades 1–2 audio instructions.
 * Strictly user-triggered — NEVER autoplays audio.
 */
export function speakLessonGuide(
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
  const preferredVoice = voices.find((v) => v.lang.toLowerCase().startsWith('vi'));
  if (preferredVoice) {
    utterance.voice = preferredVoice;
  }

  utterance.onstart = () => onStateChange?.(true);
  utterance.onend = () => onStateChange?.(false);
  utterance.onerror = () => onStateChange?.(false);

  window.speechSynthesis.speak(utterance);
}

export function stopLessonGuide(): void {
  if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
    window.speechSynthesis.cancel();
  }
}
