import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var authSession: AuthSession
    @State private var phone = ""
    @State private var code = ""
    @State private var baseURL = "http://127.0.0.1:8000"
    @State private var isSubmitting = false
    @State private var isSending = false
    @State private var bootstrapRequired = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            VStack(alignment: .leading, spacing: 8) {
                Text("LiquorPOS").font(.largeTitle.bold())
                Text("手机号验证码登录").foregroundStyle(LPTheme.Colors.mutedText)
            }.frame(maxWidth: .infinity, alignment: .leading)

            LPFormSection(title: "登录信息") {
                TextField("手机号码", text: $phone).keyboardType(.phonePad).textFieldStyle(.roundedBorder)
                TextField("短信验证码", text: $code).keyboardType(.numberPad).textFieldStyle(.roundedBorder)
                Button(isSending ? "发送中..." : "获取验证码") { sendCode() }.disabled(isSending)
                TextField("服务地址", text: $baseURL).textInputAutocapitalization(.never).textFieldStyle(.roundedBorder)
                if let errorMessage { Text(errorMessage).font(.footnote).foregroundStyle(LPTheme.Colors.danger) }
            }

            Button(isSubmitting ? "登录中..." : "登录") { submit() }
                .buttonStyle(.borderedProminent).controlSize(.large).disabled(isSubmitting)
                .accessibilityIdentifier("loginButton")

            if bootstrapRequired {
                NavigationLink("首次创建超级管理员", value: AppRoute.bootstrapAdmin(baseURL))
            } else {
                NavigationLink("注册账号", value: AppRoute.register(baseURL))
            }
            Spacer()
        }
        .padding(20)
        .background(LPTheme.Colors.background.ignoresSafeArea())
        .task { bootstrapRequired = (try? await authSession.bootstrapStatus(baseURL: baseURL)) ?? false }
    }

    private func sendCode() {
        guard !phone.isEmpty else { errorMessage = "请输入手机号码"; return }
        isSending = true; errorMessage = nil
        Task { defer { isSending = false }; do { try await authSession.sendCode(phone: phone, purpose: "login", baseURL: baseURL) } catch { errorMessage = error.localizedDescription } }
    }

    private func submit() {
        guard !phone.isEmpty, !code.isEmpty, !baseURL.isEmpty else { errorMessage = "请填写完整登录信息"; return }
        isSubmitting = true; errorMessage = nil
        Task { defer { isSubmitting = false }; do { try await authSession.login(phone: phone, code: code, baseURL: baseURL) } catch { errorMessage = error.localizedDescription } }
    }
}
