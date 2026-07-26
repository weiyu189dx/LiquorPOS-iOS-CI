import Foundation

struct APIEnvelope<T: Decodable>: Decodable {
    let success: Bool
    let message: String
    let data: T?
    let requestId: String

    enum CodingKeys: String, CodingKey {
        case success, message, data
        case requestId = "request_id"
    }
}

struct APIPagination: Decodable {
    let page: Int
    let pageSize: Int
    let total: Int
    let totalPages: Int

    enum CodingKeys: String, CodingKey {
        case page, total
        case pageSize = "page_size"
        case totalPages = "total_pages"
    }
}

struct APIListData<T: Decodable>: Decodable {
    let items: [T]
    let pagination: APIPagination
    let actions: [String: Bool]
}

struct APIErrorPayload: Decodable {
    let errorCode: String
    let details: JSONValue?

    enum CodingKeys: String, CodingKey {
        case errorCode = "error_code"
        case details
    }
}

enum JSONValue: Decodable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case object([String: JSONValue])
    case array([JSONValue])
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() { self = .null }
        else if let value = try? container.decode(Bool.self) { self = .bool(value) }
        else if let value = try? container.decode(Double.self) { self = .number(value) }
        else if let value = try? container.decode(String.self) { self = .string(value) }
        else if let value = try? container.decode([String: JSONValue].self) { self = .object(value) }
        else { self = .array(try container.decode([JSONValue].self)) }
    }
}
