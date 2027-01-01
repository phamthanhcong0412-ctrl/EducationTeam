import React, { useMemo, useState } from 'react';
import {
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  HelpCircle,
  Lightbulb,
  RotateCcw,
  XCircle,
} from 'lucide-react';
import { useAppState } from '../state/AppStateContext';
import { EXERCISES, LESSONS } from '../data/mockCatalog';
import { ExerciseType, getGradeBand } from '../models/types';
import { EmptyStateView, PrimaryButton, ProgressIndicator } from '../components/DesignSystem';

export function ExerciseScreen({ lessonId }: { lessonId: string }) {
  const { state, popRoute, recordExerciseResult, toggleLessonCompleted } = useAppState();
  const lesson = LESSONS.find((l) => l.id === lessonId);
  const questions = lesson?.exerciseSetId ? EXERCISES[lesson.exerciseSetId] || [] : [];
  const gradeBand = getGradeBand(state.profile.gradeId);

  const [currentIndex, setCurrentIndex] = useState(0);
  const [selectedOption, setSelectedOption] = useState<string | null>(null);
  // Tap-to-match state for Matching exercises (accessible alternative to drag & drop)
  const [activeLeftId, setActiveLeftId] = useState<string | null>(null);
  const [matchedPairs, setMatchedPairs] = useState<Record<string, string>>({}); // leftId -> rightText

  const [checkedStatus, setCheckedStatus] = useState<'idle' | 'correct' | 'wrong'>('idle');
  const [consecutiveWrong, setConsecutiveWrong] = useState(0);
  const [firstTryWrongTopics, setFirstTryWrongTopics] = useState<string[]>([]);
  const [correctCount, setCorrectCount] = useState(0);
  const [finished, setFinished] = useState(false);

  const currentQuestion = questions[currentIndex];

  // Deterministic shuffled right-hand options per question so Matching isn't trivially aligned
  const shuffledRightItems = useMemo(() => {
    if (!currentQuestion?.matchingPairs) return [];
    const items = currentQuestion.matchingPairs.map((p) => p.right);
    return items.length > 1 ? [...items.slice(1), items[0]] : items;
  }, [currentQuestion]);

  if (!lesson || questions.length === 0) {
    return (
      <div className="py-10">
        <EmptyStateView
          title="Chưa có câu hỏi luyện tập"
          description="Bài học này chưa có bộ câu hỏi luyện tập."
          actionLabel="Quay lại bài học"
          onAction={popRoute}
        />
      </div>
    );
  }

  const resetQuestionState = () => {
    setSelectedOption(null);
    setActiveLeftId(null);
    setMatchedPairs({});
    setCheckedStatus('idle');
    setConsecutiveWrong(0);
  };

  const handleRestartAll = () => {
    setCurrentIndex(0);
    setCorrectCount(0);
    setFirstTryWrongTopics([]);
    setFinished(false);
    resetQuestionState();
  };

  const handleTapLeft = (leftId: string) => {
    if (checkedStatus === 'correct') return;
    setActiveLeftId((prev) => (prev === leftId ? null : leftId));
  };

  const handleTapRight = (rightText: string) => {
    if (checkedStatus === 'correct' || !activeLeftId) return;
    setMatchedPairs((prev) => {
      const next = { ...prev };
      // Ensure 1-to-1 mapping by clearing any previous left item mapped to this rightText
      for (const k of Object.keys(next)) {
        if (next[k] === rightText) delete next[k];
      }
      next[activeLeftId] = rightText;
      return next;
    });
    setActiveLeftId(null);
    if (checkedStatus === 'wrong') setCheckedStatus('idle');
  };

  const canCheckAnswer = (() => {
    if (!currentQuestion) return false;
    if (currentQuestion.type === ExerciseType.Matching) {
      return (
        Object.keys(matchedPairs).length === (currentQuestion.matchingPairs?.length || 0)
      );
    }
    return selectedOption !== null;
  })();

  const handleCheck = () => {
    if (!currentQuestion || !canCheckAnswer) return;

    let isCorrect = false;
    if (currentQuestion.type === ExerciseType.Matching) {
      isCorrect = (currentQuestion.matchingPairs || []).every(
        (pair) => matchedPairs[pair.id] === pair.right
      );
    } else {
      isCorrect = selectedOption === currentQuestion.correctAnswer;
    }

    if (isCorrect) {
      setCheckedStatus('correct');
      if (consecutiveWrong === 0) {
        setCorrectCount((c) => c + 1);
      }
    } else {
      setCheckedStatus('wrong');
      setConsecutiveWrong((w) => w + 1);
      setFirstTryWrongTopics((prev) =>
        prev.includes(currentQuestion.topicTag) ? prev : [...prev, currentQuestion.topicTag]
      );
    }
  };

  const handleNext = () => {
    if (currentIndex + 1 >= questions.length) {
      const finalScore = correctCount;
      recordExerciseResult(lesson.id, finalScore, questions.length);
      setFinished(true);
    } else {
      setCurrentIndex((i) => i + 1);
      resetQuestionState();
    }
  };

  if (finished) {
    return (
      <div className="max-w-2xl mx-auto py-4 space-y-6">
        <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 sm:p-8 text-center space-y-5">
          <div className="w-16 h-16 rounded-3xl bg-[#22A99A]/15 text-[#22A99A] flex items-center justify-center mx-auto">
            <CheckCircle2 size={34} />
          </div>
          <div>
            <h1 className="font-display font-bold text-2xl sm:text-3xl text-[#202640] dark:text-[#F3F5FD]">
              Hoàn thành luyện tập!
            </h1>
            <p className="text-sm sm:text-base text-[#687089] dark:text-[#A5AEC8] mt-1.5">
              Con đã làm hết {questions.length} câu hỏi trong bài “{lesson.title}”.
            </p>
          </div>

          <div className="bg-[#F7F8FC] dark:bg-[#232A45] rounded-2xl p-5 inline-block min-w-[220px]">
            <div className="text-xs text-[#687089] dark:text-[#A5AEC8]">Đúng ngay lần đầu</div>
            <div className="font-display font-bold text-3xl text-[#4F63E6] dark:text-[#8190F7] tabular-nums mt-1">
              {correctCount} / {questions.length} câu
            </div>
          </div>

          {firstTryWrongTopics.length > 0 ? (
            <div className="text-left bg-[#FFF9EA] dark:bg-[#2A251A] border border-[#FFCB66]/45 rounded-2xl p-4">
              <div className="text-sm font-bold text-[#202640] dark:text-[#FFE3A6]">
                Phần con nên xem lại trong đề cương:
              </div>
              <ul className="list-disc pl-5 mt-1.5 text-sm text-[#575E78] dark:text-[#D1C9B8] space-y-1">
                {firstTryWrongTopics.map((topic) => (
                  <li key={topic}>{topic}</li>
                ))}
              </ul>
            </div>
          ) : (
            <p className="text-sm font-semibold text-[#177A6F] dark:text-[#4AD6C6]">
              Tuyệt vời! Con đã nắm rất chắc các kiến thức trong bài này.
            </p>
          )}

          <div className="pt-3 flex flex-col sm:flex-row items-center justify-center gap-3">
            <PrimaryButton variant="outline" gradeBand={gradeBand} onClick={handleRestartAll}>
              <RotateCcw size={18} />
              <span>Làm lại bài tập</span>
            </PrimaryButton>
            <PrimaryButton
              variant="secondary"
              gradeBand={gradeBand}
              onClick={() => {
                toggleLessonCompleted(lesson.id, true);
                popRoute();
              }}
            >
              <CheckCircle2 size={18} />
              <span>Đánh dấu đã học & Quay lại</span>
            </PrimaryButton>
          </div>
        </div>
      </div>
    );
  }

  const typeLabel = {
    [ExerciseType.MultipleChoice]: 'Trắc nghiệm chọn một đáp án',
    [ExerciseType.TrueFalse]: 'Câu hỏi Đúng / Sai',
    [ExerciseType.Matching]: 'Ghép cặp (Chạm chọn lần lượt)',
  }[currentQuestion.type];

  return (
    <div className="max-w-2xl mx-auto space-y-6 pb-8">
      {/* Header */}
      <div className="flex items-center justify-between gap-4">
        <button
          type="button"
          onClick={popRoute}
          className="min-h-[44px] px-3.5 rounded-2xl bg-white dark:bg-[#1A2035] border border-[#202640]/10 dark:border-white/10 inline-flex items-center gap-2 text-sm font-semibold text-[#202640] dark:text-[#F3F5FD] cursor-pointer"
        >
          <ArrowLeft size={18} />
          <span>Thoát</span>
        </button>

        <div className="font-display font-bold text-base text-[#202640] dark:text-[#F3F5FD] tabular-nums">
          Câu {currentIndex + 1}/{questions.length}
        </div>
      </div>

      <ProgressIndicator value={(currentIndex + (checkedStatus === 'correct' ? 1 : 0)) / questions.length} />

      {/* Question Card */}
      <div className="bg-white dark:bg-[#1A2035] border border-[#202640]/8 dark:border-white/10 rounded-3xl p-6 sm:p-8 space-y-6">
        <div>
          <div className="text-xs font-medium text-[#4F63E6] dark:text-[#8190F7] flex items-center gap-2">
            <span>{typeLabel}</span>
            <span aria-hidden="true">·</span>
            <span>Không giới hạn thời gian</span>
          </div>
          <h1 className="font-display font-bold text-xl sm:text-2xl text-[#202640] dark:text-[#F3F5FD] mt-2 leading-snug">
            {currentQuestion.prompt}
          </h1>
        </div>

        {/* Options: Multiple Choice & True/False */}
        {(currentQuestion.type === ExerciseType.MultipleChoice ||
          currentQuestion.type === ExerciseType.TrueFalse) && (
          <div
            className={`grid gap-3 ${
              currentQuestion.type === ExerciseType.TrueFalse
                ? 'grid-cols-2'
                : 'grid-cols-1'
            }`}
          >
            {(currentQuestion.options || []).map((opt) => {
              const isSelected = selectedOption === opt;
              const showCorrectHighlight =
                checkedStatus === 'correct' && opt === currentQuestion.correctAnswer;
              const showWrongHighlight = checkedStatus === 'wrong' && isSelected;

              return (
                <button
                  key={opt}
                  type="button"
                  disabled={checkedStatus === 'correct'}
                  onClick={() => {
                    setSelectedOption(opt);
                    if (checkedStatus === 'wrong') setCheckedStatus('idle');
                  }}
                  aria-pressed={isSelected}
                  className={`min-h-[56px] p-4 rounded-2xl border-2 text-left font-semibold text-base flex items-center justify-between gap-3 transition-all cursor-pointer ${
                    showCorrectHighlight
                      ? 'border-[#22A99A] bg-[#22A99A]/12 text-[#177A6F] dark:text-[#4AD6C6]'
                      : showWrongHighlight
                      ? 'border-rose-500 bg-rose-500/10 text-rose-700 dark:text-rose-300'
                      : isSelected
                      ? 'border-[#4F63E6] bg-[#4F63E6]/10 text-[#202640] dark:text-[#F3F5FD]'
                      : 'border-[#202640]/10 dark:border-white/12 bg-[#F7F8FC] dark:bg-[#232A45]/70 text-[#202640] dark:text-[#F3F5FD] hover:border-[#4F63E6]/50'
                  }`}
                >
                  <span>{opt}</span>
                  {showCorrectHighlight && <CheckCircle2 size={20} className="shrink-0" />}
                  {showWrongHighlight && <XCircle size={20} className="shrink-0" />}
                </button>
              );
            })}
          </div>
        )}

        {/* Matching Pairs (Accessible Tap-to-Select) */}
        {currentQuestion.type === ExerciseType.Matching && currentQuestion.matchingPairs && (
          <div className="space-y-3">
            <p className="text-xs text-[#687089] dark:text-[#A5AEC8]">
              Bước 1: Chạm một ô ở cột trái. Bước 2: Chạm ô tương ứng ở cột phải để ghép cặp.
            </p>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              {/* Left Column */}
              <div className="space-y-2.5">
                {currentQuestion.matchingPairs.map((pair, idx) => {
                  const isActive = activeLeftId === pair.id;
                  const chosenRight = matchedPairs[pair.id];
                  return (
                    <button
                      key={pair.id}
                      type="button"
                      disabled={checkedStatus === 'correct'}
                      onClick={() => handleTapLeft(pair.id)}
                      className={`w-full min-h-[56px] p-3.5 rounded-2xl border-2 text-left transition-all cursor-pointer ${
                        isActive
                          ? 'border-[#4F63E6] bg-[#4F63E6]/12'
                          : chosenRight
                          ? 'border-[#22A99A]/60 bg-[#22A99A]/8'
                          : 'border-[#202640]/10 dark:border-white/12 bg-[#F7F8FC] dark:bg-[#232A45]/70'
                      }`}
                    >
                      <div className="font-semibold text-sm sm:text-base text-[#202640] dark:text-[#F3F5FD]">
                        {idx + 1}. {pair.left}
                      </div>
                      {chosenRight && (
                        <div className="text-xs font-semibold text-[#177A6F] dark:text-[#4AD6C6] mt-1">
                          Đã ghép với: {chosenRight}
                        </div>
                      )}
                    </button>
                  );
                })}
              </div>

              {/* Right Column */}
              <div className="space-y-2.5">
                {shuffledRightItems.map((rightText) => {
                  const pairedLeft = currentQuestion.matchingPairs?.find(
                    (p) => matchedPairs[p.id] === rightText
                  );
                  return (
                    <button
                      key={rightText}
                      type="button"
                      disabled={checkedStatus === 'correct' || !activeLeftId}
                      onClick={() => handleTapRight(rightText)}
                      className={`w-full min-h-[56px] p-3.5 rounded-2xl border-2 text-left transition-all cursor-pointer disabled:cursor-default ${
                        activeLeftId
                          ? 'border-[#4F63E6]/45 bg-white dark:bg-[#232A45] hover:border-[#4F63E6]'
                          : pairedLeft
                          ? 'border-[#22A99A]/60 bg-[#22A99A]/8'
                          : 'border-[#202640]/10 dark:border-white/12 bg-[#F7F8FC] dark:bg-[#232A45]/50'
                      }`}
                    >
                      <div className="font-semibold text-sm sm:text-base text-[#202640] dark:text-[#F3F5FD]">
                        {rightText}
                      </div>
                      {pairedLeft && (
                        <div className="text-xs text-[#687089] dark:text-[#A5AEC8] mt-0.5">
                          Đang nối với “{pairedLeft.left}”
                        </div>
                      )}
                    </button>
                  );
                })}
              </div>
            </div>
          </div>
        )}

        {/* Feedback Banner (Color + Icon + Clear Text) */}
        {checkedStatus === 'correct' && (
          <div className="p-4 rounded-2xl bg-[#22A99A]/12 border border-[#22A99A]/35 text-[#146B62] dark:text-[#6EE2D4] space-y-1">
            <div className="font-bold text-sm flex items-center gap-2">
              <CheckCircle2 size={18} />
              <span>Chính xác! Làm tốt lắm.</span>
            </div>
            <p className="text-sm leading-relaxed">{currentQuestion.explanation}</p>
          </div>
        )}

        {checkedStatus === 'wrong' && (
          <div className="p-4 rounded-2xl bg-rose-500/10 border border-rose-500/30 text-rose-800 dark:text-rose-200 space-y-2">
            <div className="font-bold text-sm flex items-center gap-2">
              <HelpCircle size={18} />
              <span>Chưa đúng lắm, con bình tĩnh thử chọn lại nhé!</span>
            </div>
            {consecutiveWrong >= 2 && (
              <div className="p-3 rounded-xl bg-[#FFF9EA] dark:bg-[#2A251A] text-[#202640] dark:text-[#FFE3A6] text-sm flex items-start gap-2 border border-[#FFCB66]/45">
                <Lightbulb size={18} className="text-[#C27D1A] dark:text-[#FFCB66] shrink-0 mt-0.5" />
                <div>
                  <span className="font-bold">Gợi ý của cô: </span>
                  {currentQuestion.hint}
                </div>
              </div>
            )}
          </div>
        )}

        {/* Action Button */}
        <div className="pt-2 flex justify-end">
          {checkedStatus === 'correct' ? (
            <PrimaryButton variant="secondary" gradeBand={gradeBand} onClick={handleNext} fullWidth className="sm:w-auto sm:min-w-[200px]">
              <span>{currentIndex + 1 >= questions.length ? 'Xem kết quả' : 'Câu tiếp theo'}</span>
              <ArrowRight size={18} />
            </PrimaryButton>
          ) : (
            <PrimaryButton
              gradeBand={gradeBand}
              disabled={!canCheckAnswer}
              onClick={handleCheck}
              fullWidth
              className="sm:w-auto sm:min-w-[200px]"
            >
              Kiểm tra đáp án
            </PrimaryButton>
          )}
        </div>
      </div>

      <p className="text-center text-xs text-[#687089] dark:text-[#A5AEC8]">
        Nội dung câu hỏi minh họa phục vụ bản demo · Đáp án hiển thị giải thích ngay sau khi kiểm tra
      </p>
    </div>
  );
}
