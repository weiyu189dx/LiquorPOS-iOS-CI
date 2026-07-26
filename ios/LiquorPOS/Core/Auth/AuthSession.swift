import Foundation

@MainActor
final class AuthSession: ObservableObject {
    enum State { case loading; case signedOut; case signedIn(User) }

    @Published private(set) var state: State = .loading
    @Published var toast: LPToast?

    let tokenStore: TokenStore
    let apiClient: APIClient
    lazy var repository = LiquorPOSRepository(client: apiClient)

    init(tokenStore: TokenStore = TokenStore()) {
        self.tokenStore = tokenStore
        self.apiClient = APIClient(tokenStore: tokenStore)
    }

    var currentUser: User? {
        if case .signedIn(let user) = state { return user }
        return nil
    }

    func restore() async {
        guard (try? tokenStore.load()) != nil else { state = .signedOut; return }
        do {
            let envelope = try await apiClient.request(path: "/api/v2/auth/me", responseType: APIEnvelope<User>.self)
            state = envelope.data.map(State.signedIn) ?? .signedOut
        } catch { state = .signedOut }
    }

    func bootstrapStatus(baseURL: String) async throws -> Bool {
        tokenStore.saveBaseURL(baseURL)
        let envelope = try await apiClient.request(
            path: "/api/v2/auth/bootstrap/status",
            responseType: APIEnvelope<BootstrapStatusResponse>.self
        )
        return envelope.data?.bootstrapRequired ?? false
    }

    func sendCode(phone: String, purpose: String, baseURL: String) async throws {
        tokenStore.saveBaseURL(baseURL)
        _ = try await apiClient.request(
            path: "/api/v2/auth/send-code", method: "POST",
            body: SendCodeRequest(phone: phone, purpose: purpose),
            responseType: APIEnvelope<SendCodeResponse>.self
        )
    }

    func login(phone: String, code: String, baseURL: String) async throws {
        tokenStore.saveBaseURL(baseURL)
        let envelope = try await apiClient.request(
            path: "/api/v2/auth/login", method: "POST",
            body: LoginRequest(phone: phone, code: code, platform: "MOBILE"),
            responseType: APIEnvelope<LoginResponse>.self
        )
        try acceptLogin(envelope)
    }

    func register(name: String, phone: String, code: String, baseURL: String) async throws {
        tokenStore.saveBaseURL(baseURL)
        _ = try await apiClient.request(
            path: "/api/v2/auth/register", method: "POST",
            body: RegisterRequest(name: name, phone: phone, code: code),
            responseType: APIEnvelope<RegisterResponse>.self
        )
    }

    func bootstrapAdmin(name: String, phone: String, code: String, baseURL: String) async throws {
        tokenStore.saveBaseURL(baseURL)
        let envelope = try await apiClient.request(
            path: "/api/v2/auth/bootstrap/admin", method: "POST",
            body: BootstrapAdminRequest(name: name, phone: phone, code: code, platform: "MOBILE"),
            responseType: APIEnvelope<LoginResponse>.self
        )
        try acceptLogin(envelope)
    }

    private func acceptLogin(_ envelope: APIEnvelope<LoginResponse>) throws {
        guard let data = envelope.data else { throw APIError.server(envelope.message) }
        try tokenStore.save(AuthToken(accessToken: data.accessToken, refreshToken: data.refreshToken))
        state = .signedIn(data.user)
        toast = LPToast(message: "登录成功", style: .success)
    }

    func logout() {
        let accessToken = try? tokenStore.load()?.accessToken
        Task {
            _ = try? await apiClient.request(
                path: "/api/v2/auth/logout", method: "POST",
                headers: accessToken.flatMap { $0 }.map { ["Authorization": "Bearer \($0)"] } ?? [:],
                responseType: APIEnvelope<LogoutResponse>.self
            )
        }
        tokenStore.clear()
        state = .signedOut
        toast = LPToast(message: "已退出登录", style: .info)
    }
}

private struct LoginRequest: Encodable { let phone: String; let code: String; let platform: String }
private struct SendCodeRequest: Encodable { let phone: String; let purpose: String }
private struct SendCodeResponse: Decodable { let expireSeconds: Int?; enum CodingKeys: String, CodingKey { case expireSeconds = "expire_seconds" } }
private struct RegisterRequest: Encodable { let name: String; let phone: String; let code: String }
private struct RegisterResponse: Decodable { let staffId: Int; let status: String; enum CodingKeys: String, CodingKey { case staffId = "staff_id"; case status } }
private struct BootstrapAdminRequest: Encodable { let name: String; let phone: String; let code: String; let platform: String }
private struct BootstrapStatusResponse: Decodable { let bootstrapRequired: Bool; enum CodingKeys: String, CodingKey { case bootstrapRequired = "bootstrap_required" } }

private struct LoginResponse: Decodable {
    let accessToken: String
    let refreshToken: String?
    let user: User
    enum CodingKeys: String, CodingKey { case user; case accessToken = "access_token"; case refreshToken = "refresh_token" }
}

private struct LogoutResponse: Decodable { let revoked: Bool }
