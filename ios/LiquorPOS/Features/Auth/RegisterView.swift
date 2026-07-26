import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var authSession: AuthSession
    @Environment(\.dismiss) private var dismiss
    let baseURL: String
    @State private var name = ""
    @State private var phone = ""
    @State private var code = ""
    @State private var isSubmitting = false
    @State private var isSending = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                LPFormSection(title: "注册账号") {
                    TextField("姓名", text: $name).textFieldStyle(.roundedBorder)
                    TextField("手机号码", text: $phone).keyboardType(.phonePad).textFieldStyle(.roundedBorder)
                    TextField("短信验证码", text: $code).keyboardType(.numberPad).textFieldStyle(.roundedBorder)
                    Button(isSending ? "发送中..." : "获取验证码") { sendCode() }.disabled(isSending)
                    if let errorMessage { Text(errorMessage).font(.footnote).foregroundStyle(LPTheme.Colors.danger) }
                }
                Button(isSubmitting ? "提交中..." : "提交注册") { submit() }.buttonStyle(.borderedProminent).disabled(isSubmitting)
            }.padding(20)
        }
        .background(LPTheme.Colors.background.ignoresSafeArea())
        .navigationTitle("注册").navigationBarTitleDisplayMode(.inline)
    }

    private func sendCode() {
        guard !phone.isEmpty else { errorMessage = "请输入手机号码"; return }
        isSending = true; errorMessage = nil
        Task { defer { isSending = false }; do { try await authSession.sendCode(phone: phone, purpose: "register", baseURL: baseURL) } catch { errorMessage = error.localizedDescription } }
    }

    private func submit() {
        guard !name.isEmpty, !phone.isEmpty, !code.isEmpty else { errorMessage = "请填写完整注册信息"; return }
        isSubmitting = true; errorMessage = nil
        Task { defer { isSubmitting = false }; do { try await authSession.register(name: name, phone: phone, code: code, baseURL: baseURL); dismiss() } catch { errorMessage = error.localizedDescription } }
    }
}
