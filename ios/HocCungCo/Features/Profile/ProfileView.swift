import SwiftUI

public struct ProfileView: View {
    @EnvironmentObject private var store: AppStore
    @Binding public var path: NavigationPath
    @State private var showParentalGate = false
    @State private var parentUnlocked = false
    @State private var mergeBanner: String? = nil

    public var body: some View {
        Form {
            Section("Hồ sơ học sinh") {
                HStack {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(DesignTokens.primary)
                    VStack(alignment: .leading) {
                        Text(store.profile.displayName).font(.headline)
                        Text("Lớp \(store.profile.gradeId) · \(store.profile.role == .student ? "Học sinh (Demo)" : "Chế độ khách")")
                            .font(.caption).foregroundStyle(DesignTokens.textSecondary)
                    }
                }
                Picker("Khối lớp hiện tại", selection: Binding(
                    get: { store.profile.gradeId },
                    set: { store.setGrade($0) }
                )) {
                    ForEach(MockCatalog.grades) { g in
                        Text(g.label).tag(g.id)
                    }
                }
            }

            Section("Nhóm học của cô") {
                NavigationLink(value: AppDestination.joinGroup) {
                    Label("Nhập mã mời tham gia nhóm", systemImage: "key.fill")
                }
                ForEach(MockCatalog.studyGroups.filter { store.joinedGroupIds.contains($0.id) }) { g in
                    Text(g.name).font(.subheadline)
                }
            }

            Section("Tùy chọn hiển thị & âm thanh") {
                Toggle("Đọc hướng dẫn bằng giọng nói", isOn: $store.soundEnabled)
                Picker("Giao diện", selection: $store.preferredColorSchemeRaw) {
                    Text("Theo hệ thống").tag("system")
                    Text("Sáng").tag("light")
                    Text("Tối").tag("dark")
                }
            }

            Section("Tài khoản (Luồng minh họa)") {
                if store.profile.role == .student {
                    Button("Đăng xuất về chế độ khách", role: .destructive) { store.signOutToGuest() }
                } else {
                    Button("Đăng nhập demo & Hợp nhất tiến độ") {
                        let count = store.signInDemoStudent(email: "hocsinh.demo@hoccungco.vn")
                        mergeBanner = "Đã hợp nhất tiến độ (\(count) bài) mà không ghi đè mất dữ liệu."
                    }
                }
                if let mergeBanner {
                    Text(mergeBanner).font(.caption).foregroundStyle(DesignTokens.secondary)
                }
            }

            Section("Mục dành cho phụ huynh") {
                if parentUnlocked {
                    Picker("Mô phỏng trạng thái mạng (QA)", selection: $store.simulationMode) {
                        ForEach(NetworkSimulationMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    Button("Khóa khu vực phụ huynh") { parentUnlocked = false }
                } else {
                    Button("Mở khóa mục phụ huynh (Cần xác nhận người lớn)") {
                        showParentalGate = true
                    }
                }
            }
        }
        .navigationTitle("Cá nhân")
        .sheet(isPresented: $showParentalGate) {
            ParentalGateView {
                showParentalGate = false
                parentUnlocked = true
            }
        }
    }
}

public struct ParentalGateView: View {
    @Environment(\.dismiss) private var dismiss
    public let onVerified: () -> Void
    @State private var answer = ""
    @State private var wrong = false

    public var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "shield.lefthalf.filled").font(.largeTitle).foregroundStyle(DesignTokens.primary)
                Text("Xác nhận dành cho phụ huynh").font(.title3.bold())
                Text("Vui lòng nhập kết quả phép tính: 7 × 6 = ?").font(.headline)
                TextField("Nhập đáp số", text: $answer)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 160)
                if wrong {
                    Text("Kết quả chưa đúng, vui lòng thử lại.").font(.caption).foregroundStyle(.red)
                }
                PrimaryButton(title: "Xác nhận") {
                    if Int(answer.trimmingCharacters(in: .whitespaces)) == 42 {
                        onVerified()
                    } else {
                        wrong = true
                    }
                }
                Spacer()
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Hủy") { dismiss() } }
            }
        }
    }
}

public struct JoinGroupView: View {
    @EnvironmentObject private var store: AppStore
    @State private var code: String = ""
    @State private var previewGroup: StudyGroup? = nil
    @State private var statusMessage: String? = nil

    public var body: some View {
        Form {
            Section("Nhập mã mời (Demo: LOP3A-2026, HET-HAN-2025)") {
                TextField("Mã mời nhóm học", text: $code)
                    .textInputAutocapitalization(.characters)
                Button("Kiểm tra mã") { Task { await lookup() } }
                    .disabled(code.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            if let group = previewGroup {
                Section("Thông tin nhóm trước khi tham gia") {
                    Text(group.name).font(.headline)
                    Text("Lớp \(group.gradeId) · \(group.description)").font(.subheadline)
                    PrimaryButton(title: "Xác nhận tham gia nhóm") {
                        store.joinGroup(group.id)
                        statusMessage = "Đã tham gia \(group.name)! Nội dung riêng của nhóm đã xuất hiện."
                        previewGroup = nil
                    }
                }
            }
            if let statusMessage {
                Section { Text(statusMessage).font(.subheadline) }
            }
        }
        .navigationTitle("Tham gia nhóm học")
    }

    private func lookup() async {
        statusMessage = nil
        previewGroup = nil
        do {
            previewGroup = try await store.repository.lookupStudyGroup(inviteCode: code, joinedGroupIds: store.joinedGroupIds)
        } catch let err as AppError {
            statusMessage = err.localizedDescription
        } catch {
            statusMessage = AppError.serverUnavailable.localizedDescription
        }
    }
}
