import SwiftUI

public struct OnboardingView: View {
    @EnvironmentObject private var store: AppStore
    @State private var step: Int = 0
    @State private var gradeId: Int = 3
    @State private var favoriteSubjects: Set<String> = ["toan", "tieng-viet"]
    @State private var avatarId: String = "owl"
    @State private var displayName: String = ""

    private let introPages: [(String, String, String)] = [
        ("Học nhẹ nhàng cùng cô giáo", "Tìm đúng bài theo lớp, môn và chương. Xem bài giảng và đọc đề cương gọn gàng.", "book.pages.fill"),
        ("Luyện tập thân thiện", "Không đếm ngược gây áp lực, có gợi ý khi sai 2 lần liên tiếp.", "checkmark.seal.fill"),
        ("Khám phá không cần đăng nhập", "Học ngay các bài công khai và lưu tiến độ trên thiết bị. Không hỏi số điện thoại hay địa chỉ.", "hand.wave.fill")
    ]

    public var body: some View {
        NavigationStack {
            VStack(spacing: DesignTokens.Spacing.lg) {
                if step < 3 {
                    Spacer()
                    Image(systemName: introPages[step].2)
                        .font(.system(size: 64))
                        .foregroundStyle(DesignTokens.primary)
                    Text(introPages[step].0)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                    Text(introPages[step].1)
                        .font(.body)
                        .foregroundStyle(DesignTokens.textSecondary)
                        .multilineTextAlignment(.center)
                    Spacer()
                    PrimaryButton(title: step == 2 ? "Chọn khối lớp" : "Tiếp tục") {
                        step += 1
                    }
                    .accessibilityIdentifier("onboarding_next_button")
                } else if step == 3 {
                    Text("Con đang học lớp mấy?").font(.title2.bold())
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(MockCatalog.grades) { g in
                            Button {
                                gradeId = g.id
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(g.label).font(.headline)
                                    Text(g.subtitle).font(.caption).foregroundStyle(DesignTokens.textSecondary)
                                }
                                .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
                                .padding()
                                .background(gradeId == g.id ? DesignTokens.primary.opacity(0.14) : DesignTokens.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.lg))
                                .overlay(RoundedRectangle(cornerRadius: DesignTokens.Radius.lg).stroke(gradeId == g.id ? DesignTokens.primary : .clear, lineWidth: 2))
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("grade_option_\(g.id)")
                        }
                    }
                    Spacer()
                    PrimaryButton(title: "Tiếp tục", gradeBand: GradeBand.from(gradeId: gradeId)) {
                        step = 4
                    }
                } else {
                    Text("Tên gọi thân mật (tùy chọn)").font(.title2.bold())
                    TextField("Ví dụ: Minh An", text: $displayName)
                        .textFieldStyle(.roundedBorder)
                        .frame(minHeight: 48)
                    Text("Không yêu cầu số điện thoại, địa chỉ hoặc ngày sinh.")
                        .font(.footnote)
                        .foregroundStyle(DesignTokens.textSecondary)
                    Spacer()
                    PrimaryButton(title: "Vào học ngay", gradeBand: GradeBand.from(gradeId: gradeId)) {
                        store.completeOnboarding(
                            gradeId: gradeId,
                            displayName: displayName,
                            avatarId: avatarId,
                            favorites: Array(favoriteSubjects)
                        )
                    }
                    .accessibilityIdentifier("onboarding_finish_button")
                }
            }
            .padding(DesignTokens.Spacing.lg)
            .background(DesignTokens.background.ignoresSafeArea())
        }
    }
}
