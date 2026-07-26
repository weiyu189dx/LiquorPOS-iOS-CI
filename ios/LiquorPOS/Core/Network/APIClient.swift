import Foundation

final class APIClient {
    private let session: URLSession
    private let tokenStore: TokenStore

    init(session: URLSession = .shared, tokenStore: TokenStore = TokenStore()) {
        self.session = session
        self.tokenStore = tokenStore
    }

    func request<T: Decodable>(
        path: String,
        method: String = "GET",
        body: Encodable? = nil,
        headers: [String: String] = [:],
        cachePolicy: URLRequest.CachePolicy = .useProtocolCachePolicy,
        responseType: T.Type
    ) async throws -> T {
        try await performRequest(
            path: path, method: method, body: body,
            headers: headers, cachePolicy: cachePolicy,
            responseType: responseType, retried: false
        )
    }

    private func performRequest<T: Decodable>(
        path: String, method: String, body: Encodable?,
        headers: [String: String], cachePolicy: URLRequest.CachePolicy,
        responseType: T.Type, retried: Bool
    ) async throws -> T {
        guard let url = URL(string: tokenStore.baseURL() + path) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.cachePolicy = cachePolicy
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(UUID().uuidString, forHTTPHeaderField: "X-Request-ID")

        if let token = try? tokenStore.load()?.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        headers.forEach { request.setValue($1, forHTTPHeaderField: $0) }

        if ["POST", "PUT", "PATCH", "DELETE"].contains(method.uppercased()),
           request.value(forHTTPHeaderField: "Idempotency-Key") == nil {
            request.setValue(UUID().uuidString, forHTTPHeaderField: "Idempotency-Key")
        }

        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(AnyEncodable(body))
        }

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            guard 200..<300 ~= http.statusCode else {
                let envelope = try? JSONDecoder().decode(APIEnvelope<APIErrorPayload>.self, from: data)
                let apiError = APIError.api(
                    status: http.statusCode,
                    errorCode: envelope?.data?.errorCode ?? "REQUEST_FAILED",
                    message: envelope?.message ?? "请求失败",
                    requestId: envelope?.requestId ?? ""
                )
                // P1: 401 拦截 + 静默刷新并重试一次
                if http.statusCode == 401, !retried, await attemptTokenRefresh() {
                    return try await performRequest(
                        path: path, method: method, body: body, headers: headers,
                        cachePolicy: cachePolicy, responseType: responseType, retried: true
                    )
                }
                if http.statusCode == 401 { throw APIError.unauthorized }
                throw apiError
            }
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                throw APIError.decoding(error)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.network(error)
        }
    }

    /// 尝试用 refresh token 静默换发 access token。成功返回 true。
    private func attemptTokenRefresh() async -> Bool {
        guard let token = try? tokenStore.load(), let refresh = token.refreshToken else { return false }
        do {
            let envelope = try await session.refresh(refreshToken: refresh, baseURL: tokenStore.baseURL())
            guard let envelope, envelope.success, let data = envelope.data else { return false }
            let updated = AuthToken(
                accessToken: data.accessToken,
                refreshToken: data.refreshToken ?? refresh
            )
            try tokenStore.save(updated)
            return true
        } catch {
            return false
        }
    }
}

private extension URLSession {
    func refresh(refreshToken: String, baseURL: String) async throws -> APIEnvelope<AuthRefreshResponse>? {
        guard let url = URL(string: baseURL + "/api/v2/auth/token/refresh") else { return nil }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(["refresh_token": refreshToken])
        let (data, response) = try await data(for: req)
        guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else { return nil }
        return try? JSONDecoder().decode(APIEnvelope<AuthRefreshResponse>.self, from: data)
    }
}

private struct EmptyPayload: Decodable {}

private struct AnyEncodable: Encodable {
    private let encodeClosure: (Encoder) throws -> Void

    init(_ wrapped: Encodable) {
        self.encodeClosure = wrapped.encode
    }

    func encode(to encoder: Encoder) throws {
        try encodeClosure(encoder)
    }
}
