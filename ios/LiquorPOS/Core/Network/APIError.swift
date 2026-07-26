import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case server(String)
    case api(status: Int, errorCode: String, message: String, requestId: String)
    case decoding(Error)
    case network(Error)
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "接口地址无效"
        case .invalidResponse: return "服务端返回异常"
        case .server(let message): return message
        case .api(_, _, let message, let requestId):
            return requestId.isEmpty ? message : "\(message)（请求号：\(requestId)）"
        case .decoding: return "数据解析失败"
        case .network(let error): return error.localizedDescription
        case .unauthorized: return "登录已失效，请重新登录"
        }
    }
}
