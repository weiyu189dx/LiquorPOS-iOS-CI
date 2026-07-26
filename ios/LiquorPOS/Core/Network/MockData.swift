import Foundation

enum MockData {
    static let products = [
        Product(id: 1, name: "飞天茅台（2026散装）", code: "SP000006", type: "茅台散装", unit: "瓶"),
        Product(id: 2, name: "飞天茅台（2026原件）", code: "SP000007", type: "茅台原箱", unit: "箱")
    ]

    static let customers = [
        Customer(id: 1, name: "客户1", contact: "13800000001"),
        Customer(id: 2, name: "客户2", contact: "13800000002")
    ]

    static let suppliers = [
        Supplier(id: 1, name: "供应商1"),
        Supplier(id: 2, name: "供应商2")
    ]

    static let purchaseOrders = [
        PurchaseOrder(id: 1, number: "PO000001", supplierName: "供应商1", status: "Draft", totalAmount: "12000", createdAt: "2026-07-04 09:00", statusLabel: "草稿", statusTone: "neutral"),
        PurchaseOrder(id: 2, number: "PO000002", supplierName: "供应商2", status: "Approved", totalAmount: "24000", createdAt: "2026-07-04 10:00", statusLabel: "已审核", statusTone: "success")
    ]

    static let salesOrders = [
        SalesOrder(id: 1, number: "SO000001", customerName: "客户1", status: "Submitted", totalAmount: 12600, createdAt: "2026-07-04 11:00", statusLabel: "待审核", statusTone: "info", actions: nil),
        SalesOrder(id: 2, number: "SO000002", customerName: "客户2", status: "Approved", totalAmount: 26000, createdAt: "2026-07-04 12:00", statusLabel: "已审核", statusTone: "success", actions: nil)
    ]

    static let inventoryItems = [
        InventoryItem(id: 1, productName: "飞天茅台（2026散装）", availableCodes: 18, reservedCodes: 2, soldCodes: 12, totalCodes: 32),
        InventoryItem(id: 2, productName: "飞天茅台（2026原件）", availableCodes: 4, reservedCodes: 1, soldCodes: 3, totalCodes: 8)
    ]

    static let employees = [
        Employee(id: 1, name: "admin", roleName: "Admin"),
        Employee(id: 2, name: "manager", roleName: "Manager")
    ]

    static let permissionGroups = [
        PermissionGroup(id: 1, name: "采购审核", description: "采购单审核与撤销"),
        PermissionGroup(id: 2, name: "销售审核", description: "销售单审核与撤销")
    ]
}
