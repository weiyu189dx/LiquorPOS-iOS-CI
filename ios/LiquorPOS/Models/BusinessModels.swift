import Foundation

// MARK: - 采购动作决策信封（列表/详情 actions 字段）
// 字段全部可选：后端 actions 信封未必返回全部键，缺失时回退 false 而非解码失败。
struct PurchaseOrderActions: Codable {
    let canSubmit: Bool?
    let canConfirm: Bool?
    let canReject: Bool?
    let canUnapprove: Bool?
    let canVoid: Bool?
    let canEdit: Bool?

    enum CodingKeys: String, CodingKey {
        case canSubmit = "can_submit"
        case canConfirm = "can_confirm"
        case canReject = "can_reject"
        case canUnapprove = "can_unapprove"
        case canVoid = "can_void"
        case canEdit = "can_edit"
    }
}

// MARK: - 采购明细
struct PurchaseItem: Codable, Identifiable, Hashable {
    let id: Int
    let productId: Int
    let productName: String
    let productType: String
    let quantity: Int
    let price: String
    let amount: String
    let bottleCodes: [String]
    let boxEntries: [PurchaseBoxEntry]

    enum CodingKeys: String, CodingKey {
        case id
        case productId = "product_id"
        case productName = "product_name"
        case productType = "product_type"
        case quantity
        case price
        case amount
        case bottleCodes = "bottle_codes"
        case boxEntries = "box_entries"
    }
}

struct PurchaseBoxEntry: Codable, Hashable {
    let boxCode: String
    let productionDate: String?
    let batchNo: String?

    enum CodingKeys: String, CodingKey {
        case boxCode = "box_code"
        case productionDate = "production_date"
        case batchNo = "batch_no"
    }
}

struct PurchaseDetailResponse: Decodable {
    let item: PurchaseOrder
    let actions: PurchaseOrderActions?
    let status: String
    let statusLabel: String?
    let statusTone: String?
    let version: Int?

    enum CodingKeys: String, CodingKey {
        case item
        case actions
        case status
        case statusLabel = "status_label"
        case statusTone = "status_tone"
        case version
    }
}

// MARK: - 销售明细
struct SalesItem: Codable, Identifiable {
    let id: Int
    let productId: Int
    let productName: String
    let productType: String
    let quantity: Int
    let price: String
    let amount: String
    /// V2 销售瓶码以换行分隔的字符串返回（与采购的数组不同）。
    let bottleCodes: String
    let boxCodes: [String]
    let boxEntries: [SalesBoxEntry]

    enum CodingKeys: String, CodingKey {
        case id
        case productId = "product_id"
        case productName = "product_name"
        case productType = "product_type"
        case quantity
        case price
        case amount
        case bottleCodes = "bottle_codes"
        case boxCodes = "box_codes"
        case boxEntries = "box_entries"
    }

    var bottleCodeList: [String] {
        bottleCodes.split(separator: "\n").map(String.init)
    }
}

struct SalesBoxEntry: Codable {
    let boxCode: String
    let productionDate: String?
    let batchNo: String?

    enum CodingKeys: String, CodingKey {
        case boxCode = "box_code"
        case productionDate = "production_date"
        case batchNo = "batch_no"
    }
}

struct SalesOrderDetailResponse: Decodable {
    let item: SalesOrder
    let actions: SalesOrderActions?
    let status: String
    let statusLabel: String?
    let statusTone: String?
    let version: Int?

    enum CodingKeys: String, CodingKey {
        case item
        case actions
        case status
        case statusLabel = "status_label"
        case statusTone = "status_tone"
        case version
    }
}

// MARK: - 追溯
struct TraceabilityBottle: Codable {
    let bottleCode: String
    let status: String
    let statusLabel: String
    let productId: Int
    let productName: String
    let boxCode: String?
    let purchaseOrderId: Int?
    let customerId: Int?
    let customerName: String?
    let traceChain: [TraceabilityNode]

    enum CodingKeys: String, CodingKey {
        case bottleCode = "bottle_code"
        case status
        case statusLabel = "status_label"
        case productId = "product_id"
        case productName = "product_name"
        case boxCode = "box_code"
        case purchaseOrderId = "purchase_order_id"
        case customerId = "customer_id"
        case customerName = "customer_name"
        case traceChain = "trace_chain"
    }
}

struct TraceabilityNode: Codable {
    let step: Int
    let action: String
    let label: String
    let ref: String?
    let date: String?

    enum CodingKeys: String, CodingKey {
        case step
        case action
        case label
        case ref
        case date
    }
}

struct TraceabilityBox: Codable {
    let boxCode: String
    let status: String
    let statusLabel: String
    let productId: Int
    let productName: String
    let batchNo: String?
    let bottleCount: Int
    let bottles: [TraceabilityBottleSummary]

    enum CodingKeys: String, CodingKey {
        case boxCode = "box_code"
        case status
        case statusLabel = "status_label"
        case productId = "product_id"
        case productName = "product_name"
        case batchNo = "batch_no"
        case bottleCount = "bottle_count"
        case bottles
    }
}

struct TraceabilityBottleSummary: Codable {
    let bottleCode: String
    let status: String

    enum CodingKeys: String, CodingKey {
        case bottleCode = "bottle_code"
        case status
    }
}

// MARK: - 状态流转 / 写操作响应
struct StatusTransitionResponse: Decodable {
    let id: Int?
    let status: String?
    let statusLabel: String?

    enum CodingKeys: String, CodingKey {
        case id
        case status
        case statusLabel = "status_label"
    }
}

struct BottleIntakeResult: Decodable {
    let itemId: Int
    let bottleCodes: [String]
    let count: Int

    enum CodingKeys: String, CodingKey {
        case itemId = "item_id"
        case bottleCodes = "bottle_codes"
        case count
    }
}

struct WrappedItem<T: Decodable>: Decodable {
    let item: T
}

struct AuthRefreshResponse: Decodable {
    let accessToken: String
    let refreshToken: String?
    let tokenType: String?
    let expiresIn: Int?

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case tokenType = "token_type"
        case expiresIn = "expires_in"
    }
}

// MARK: - 创建 / 更新请求体
struct PurchaseCreateItem: Encodable {
    let productId: Int
    let quantity: Int
    let price: String
    let remark: String
    let bottleCodes: [String]

    enum CodingKeys: String, CodingKey {
        case productId = "product_id"
        case quantity
        case price
        case remark
        case bottleCodes = "bottle_codes"
    }
}

struct PurchaseCreateBody: Encodable {
    let supplierId: Int
    let remark: String
    let items: [PurchaseCreateItem]

    enum CodingKeys: String, CodingKey {
        case supplierId = "supplier_id"
        case remark
        case items
    }
}

struct SalesCreateItem: Encodable {
    let productId: Int
    let quantity: Int
    let price: String
    let bottleCodes: [String]

    enum CodingKeys: String, CodingKey {
        case productId = "product_id"
        case quantity
        case price
        case bottleCodes = "bottle_codes"
    }
}

struct SalesCreateBody: Encodable {
    let customerId: Int
    let remark: String
    let items: [SalesCreateItem]

    enum CodingKeys: String, CodingKey {
        case customerId = "customer_id"
        case remark
        case items
    }
}

// MARK: - APIEnvelope 便捷解包
extension APIEnvelope {
    /// 成功且有 data 时返回 data，否则抛 APIError.server。
    func unwrap() throws -> T {
        guard success, let data = data else { throw APIError.server(message) }
        return data
    }
}
