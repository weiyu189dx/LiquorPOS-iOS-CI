import SwiftUI

struct BootstrapAdminView: View {
    @EnvironmentObject private var authSession: AuthSession
    let baseURL: String
    @State private var name = ""
    @State private var phone = ""
    @State private var code = ""
    @State private var isSubmitting = false
    @State private var isSending = false
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section("创建唯一超级管理员") {
                TextField("姓名", text: $name)
                TextField("手机号码", text: $phone).keyboardType(.phonePad)
                TextField("短信验证码", text: $code).keyboardType(.numberPad)
                Button(isSending ? "发送中..." : "获取验证码") { sendCode() }.disabled(isSending)
                if let errorMessage { Text(errorMessage).foregroundStyle(LPTheme.Colors.danger) }
            }
            Button(isSubmitting ? "创建中..." : "创建并进入系统") { submit() }.disabled(isSubmitting)
        }.navigationTitle("系统初始化")
    }

    private func sendCode() {
        guard !phone.isEmpty else { errorMessage = "请输入手机号码"; return }
        isSending = true; errorMessage = nil
        Task { defer { isSending = false }; do { try await authSession.sendCode(phone: phone, purpose: "bootstrap", baseURL: baseURL) } catch { errorMessage = error.localizedDescription } }
    }

    private func submit() {
        guard !name.isEmpty, !phone.isEmpty, !code.isEmpty else { errorMessage = "请填写完整信息"; return }
        isSubmitting = true; errorMessage = nil
        Task { defer { isSubmitting = false }; do { try await authSession.bootstrapAdmin(name: name, phone: phone, code: code, baseURL: baseURL) } catch { errorMessage = error.localizedDescription } }
    }
}
