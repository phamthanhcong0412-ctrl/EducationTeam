import SwiftUI

/// Pure testable exercise grading & 2-wrong-attempt hint ViewModel.
@MainActor
public final class ExerciseViewModel: ObservableObject {
    public let questions: [Exercise]
    @Published public var currentIndex: Int = 0
    @Published public var selectedOption: String? = nil
    @Published public var activeLeftId: String? = nil
    @Published public var matchedPairs: [String: String] = [:]
    @Published public var isCheckedCorrect: Bool? = nil
    @Published public var consecutiveWrongAttempts: Int = 0
    @Published public var firstTryCorrectCount: Int = 0
    @Published public var reviewTopics: [String] = []
    @Published public var isFinished: Bool = false

    public init(questions: [Exercise]) {
        self.questions = questions
    }

    public var currentQuestion: Exercise? {
        guard currentIndex < questions.count else { return nil }
        return questions[currentIndex]
    }

    public var shouldShowHint: Bool {
        consecutiveWrongAttempts >= 2
    }

    public var canSubmit: Bool {
        guard let q = currentQuestion else { return false }
        if q.type == .matching {
            return matchedPairs.count == q.matchingPairs.count
        }
        return selectedOption != nil
    }

    public func tapLeft(_ id: String) {
        guard isCheckedCorrect != true else { return }
        activeLeftId = (activeLeftId == id) ? nil : id
    }

    public func tapRight(_ rightText: String) {
        guard isCheckedCorrect != true, let leftId = activeLeftId else { return }
        for (k, v) in matchedPairs where v == rightText {
            matchedPairs.removeValue(forKey: k)
        }
        matchedPairs[leftId] = rightText
        activeLeftId = nil
        if isCheckedCorrect == false { isCheckedCorrect = nil }
    }

    public func checkAnswer() -> Bool {
        guard let q = currentQuestion, canSubmit else { return false }
        let correct: Bool
        switch q.type {
        case .multipleChoice, .trueFalse:
            correct = (selectedOption == q.correctAnswer)
        case .matching:
            correct = q.matchingPairs.allSatisfy { matchedPairs[$0.id] == $0.right }
        }

        isCheckedCorrect = correct
        if correct {
            if consecutiveWrongAttempts == 0 {
                firstTryCorrectCount += 1
            }
        } else {
            consecutiveWrongAttempts += 1
            if !reviewTopics.contains(q.topicTag) {
                reviewTopics.append(q.topicTag)
            }
        }
        return correct
    }

    public func advance() {
        if currentIndex + 1 >= questions.count {
            isFinished = true
        } else {
            currentIndex += 1
            resetCurrent()
        }
    }

    public func restart() {
        currentIndex = 0
        firstTryCorrectCount = 0
        reviewTopics = []
        isFinished = false
        resetCurrent()
    }

    private func resetCurrent() {
        selectedOption = nil
        activeLeftId = nil
        matchedPairs = [:]
        isCheckedCorrect = nil
        consecutiveWrongAttempts = 0
    }
}

public struct ExerciseView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    public let lessonId: String
    @StateObject private var vm: ExerciseViewModel

    public init(lessonId: String) {
        self.lessonId = lessonId
        let setId = MockCatalog.lessons.first(where: { $0.id == lessonId })?.exerciseSetId
        let list = setId.flatMap { MockCatalog.exercises[$0] } ?? []
        _vm = StateObject(wrappedValue: ExerciseViewModel(questions: list))
    }

    public var body: some View {
        ScrollView {
            if vm.isFinished {
                VStack(spacing: DesignTokens.Spacing.md) {
                    Image(systemName: "checkmark.seal.fill").font(.system(size: 54)).foregroundStyle(DesignTokens.secondary)
                    Text("Hoàn thành luyện tập!").font(.title2.bold())
                    Text("Đúng ngay lần đầu: \(vm.firstTryCorrectCount)/\(vm.questions.count) câu")
                        .font(.headline).monospacedDigit()
                    if !vm.reviewTopics.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Phần cần xem lại:").font(.subheadline.bold())
                            ForEach(vm.reviewTopics, id: \.self) { Text("• \($0)").font(.subheadline) }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(DesignTokens.accent.opacity(0.22), in: RoundedRectangle(cornerRadius: 16))
                    }
                    PrimaryButton(title: "Làm lại bài tập", tint: DesignTokens.primary) { vm.restart() }
                    PrimaryButton(title: "Đánh dấu đã học & Quay lại", tint: DesignTokens.secondary) {
                        store.recordExerciseScore(lessonId: lessonId, score: vm.firstTryCorrectCount, total: vm.questions.count)
                        store.toggleLessonCompleted(lessonId: lessonId, explicit: true)
                        dismiss()
                    }
                }
                .padding()
            } else if let q = vm.currentQuestion {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.md) {
                    ProgressIndicatorView(
                        value: Double(vm.currentIndex + (vm.isCheckedCorrect == true ? 1 : 0)) / Double(max(1, vm.questions.count)),
                        label: "Câu \(vm.currentIndex + 1)/\(vm.questions.count)"
                    )

                    Text(q.prompt).font(.title3.bold())

                    if q.type == .multipleChoice || q.type == .trueFalse {
                        ForEach(q.options, id: \.self) { opt in
                            let visual: ExerciseOptionView.VisualState = {
                                if vm.isCheckedCorrect == true && opt == q.correctAnswer { return .correct }
                                if vm.isCheckedCorrect == false && vm.selectedOption == opt { return .wrong }
                                if vm.selectedOption == opt { return .selected }
                                return .idle
                            }()
                            ExerciseOptionView(title: opt, state: visual) {
                                guard vm.isCheckedCorrect != true else { return }
                                vm.selectedOption = opt
                                if vm.isCheckedCorrect == false { vm.isCheckedCorrect = nil }
                            }
                        }
                    } else {
                        Text("Chạm một mục bên trái rồi chạm đáp án tương ứng bên phải:")
                            .font(.footnote).foregroundStyle(DesignTokens.textSecondary)
                        HStack(alignment: .top, spacing: 12) {
                            VStack(spacing: 8) {
                                ForEach(q.matchingPairs) { pair in
                                    Button {
                                        vm.tapLeft(pair.id)
                                    } label: {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(pair.left).font(.subheadline.bold())
                                            if let chosen = vm.matchedPairs[pair.id] {
                                                Text("→ \(chosen)").font(.caption).foregroundStyle(DesignTokens.secondary)
                                            }
                                        }
                                        .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                                        .padding(10)
                                        .background(vm.activeLeftId == pair.id ? DesignTokens.primary.opacity(0.14) : DesignTokens.surface, in: RoundedRectangle(cornerRadius: 14))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            VStack(spacing: 8) {
                                ForEach(q.matchingPairs.reversed()) { pair in
                                    Button {
                                        vm.tapRight(pair.right)
                                    } label: {
                                        Text(pair.right)
                                            .font(.subheadline.bold())
                                            .frame(maxWidth: .infinity, minHeight: 54)
                                            .padding(10)
                                            .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: 14))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    if vm.isCheckedCorrect == true {
                        Label("Chính xác! \(q.explanation)", systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(DesignTokens.secondary)
                    } else if vm.isCheckedCorrect == false {
                        VStack(alignment: .leading, spacing: 6) {
                            Label("Chưa đúng lắm, con thử lại nhé!", systemImage: "questionmark.circle.fill")
                                .font(.subheadline).foregroundStyle(.red)
                            if vm.shouldShowHint {
                                Label("Gợi ý của cô: \(q.hint)", systemImage: "lightbulb.fill")
                                    .font(.subheadline)
                                    .padding(10)
                                    .background(DesignTokens.accent.opacity(0.28), in: RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }

                    if vm.isCheckedCorrect == true {
                        PrimaryButton(title: vm.currentIndex + 1 >= vm.questions.count ? "Xem kết quả" : "Câu tiếp theo", tint: DesignTokens.secondary) {
                            vm.advance()
                        }
                    } else {
                        PrimaryButton(title: "Kiểm tra đáp án", isDisabled: !vm.canSubmit) {
                            _ = vm.checkAnswer()
                        }
                    }
                }
                .padding()
            }
        }
        .background(DesignTokens.background.ignoresSafeArea())
        .navigationTitle("Luyện tập")
    }
}
