import Foundation

struct AuthToken: Codable {
    let accessToken: String
    let refreshToken: String?
}

final class TokenStore {
    private let service = "LiquorPOS.TokenStore"
    private let account = "auth"
    private let baseURLKey = "liquorpos.baseURL"

    func save(_ token: AuthToken) throws {
        let data = try JSONEncoder().encode(token)
        let string = String(decoding: data, as: UTF8.self)
        try KeychainHelper.save(string, service: service, account: account)
    }

    func load() throws -> AuthToken? {
        guard let string = try KeychainHelper.read(service: service, account: account) else {
            return nil
        }
        let data = Data(string.utf8)
        return try JSONDecoder().decode(AuthToken.self, from: data)
    }

    func clear() {
        KeychainHelper.delete(service: service, account: account)
    }

    func saveBaseURL(_ value: String) {
        UserDefaults.standard.set(value, forKey: baseURLKey)
    }

    func baseURL() -> String {
        UserDefaults.standard.string(forKey: baseURLKey) ?? "http://127.0.0.1:8000"
    }

    /// 读取启动参数中的 `-apiBaseURL:<url>` 覆盖默认后端地址。
    /// 仅用于 UI 测试 / CI（BaseUITestCase 会注入），生产环境一般不传该参数。
    func applyLaunchOverrides() {
        for arg in CommandLine.arguments {
            guard arg.hasPrefix("-apiBaseURL:") else { continue }
            let url = String(arg.dropFirst("-apiBaseURL:".count))
            guard !url.isEmpty, url.hasPrefix("http") else { continue }
            saveBaseURL(url)
        }
    }
}
