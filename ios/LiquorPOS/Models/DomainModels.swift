import Foundation

struct Product: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let code: String
    let type: String
    let unit: String
}

struct Customer: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let contact: String?
}

struct Supplier: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
}

struct Employee: Identifiable, Codable {
    let id: Int
    let name: String
    let roleName: String
}

struct PermissionGroup: Identifiable, Codable {
    let id: Int
    let name: String
    let description: String
}

struct PurchaseOrder: Identifiable, Codable {
    let id: Int
    let number: String
    let supplierName: String
    let status: String
    let totalAmount: String?
    let createdAt: String
    let statusLabel: String?
    let statusTone: String?
    let actions: PurchaseOrderActions?
    let items: [PurchaseItem]?

    enum CodingKeys: String, CodingKey {
        case id, status
        case number = "purchase_no"
        case supplierName = "supplier_name"
        case totalAmount = "total_amount"
        case createdAt = "created_at"
        case statusLabel = "status_label"
        case statusTone = "status_tone"
        case actions
        case items
    }

    init(id: Int, number: String, supplierName: String, status: String, totalAmount: String?, createdAt: String, statusLabel: String? = nil, statusTone: String? = nil, actions: PurchaseOrderActions? = nil, items: [PurchaseItem]? = nil) {
        self.id = id
        self.number = number
        self.supplierName = supplierName
        self.status = status
        self.totalAmount = totalAmount
        self.createdAt = createdAt
        self.statusLabel = statusLabel
        self.statusTone = statusTone
        self.actions = actions
        self.items = items
    }
}

struct SalesOrder: Identifiable, Codable {
    let id: Int
    let number: String
    let customerName: String
    let status: String
    let totalAmount: Decimal
    let createdAt: String
    let statusLabel: String?
    let statusTone: String?
    let actions: SalesOrderActions?
    let items: [SalesItem]?

    enum CodingKeys: String, CodingKey {
        case id
        case number = "order_no"
        case customerName = "customer_display_name"
        case status
        case totalAmount = "total_amount"
        case createdAt = "created_at"
        case statusLabel = "status_label"
        case statusTone = "status_tone"
        case actions
        case items
    }

    init(id: Int, number: String, customerName: String, status: String, totalAmount: Decimal, createdAt: String, statusLabel: String? = nil, statusTone: String? = nil, actions: SalesOrderActions? = nil, items: [SalesItem]? = nil) {
        self.id = id
        self.number = number
        self.customerName = customerName
        self.status = status
        self.totalAmount = totalAmount
        self.createdAt = createdAt
        self.statusLabel = statusLabel
        self.statusTone = statusTone
        self.actions = actions
        self.items = items
    }
}

struct SalesOrderActions: Codable {
    let canApprove: Bool?
    let canUnapprove: Bool?
    let canSubmit: Bool?
    let canConfirm: Bool?
    let canReject: Bool?
    let canVoid: Bool?
    let canEdit: Bool?

    enum CodingKeys: String, CodingKey {
        case canApprove = "can_approve"
        case canUnapprove = "can_unapprove"
        case canSubmit = "can_submit"
        case canConfirm = "can_confirm"
        case canReject = "can_reject"
        case canVoid = "can_void"
        case canEdit = "can_edit"
    }
}

struct InventoryItem: Identifiable, Codable {
    let id: Int
    let productName: String
    let availableCodes: Int
    let reservedCodes: Int
    let soldCodes: Int
    let totalCodes: Int

    enum CodingKeys: String, CodingKey {
        case id
        case productName = "name"
        case availableCodes = "available_codes"
        case reservedCodes = "reserved_codes"
        case soldCodes = "sold_codes"
        case totalCodes = "total_codes"
    }
}
