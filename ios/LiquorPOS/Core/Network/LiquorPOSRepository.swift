import Foundation

@MainActor
final class LiquorPOSRepository: ObservableObject {
    private let client: APIClient

    /// BDA-00-3：Mock 回退仅在 Debug / Preview / 测试环境下允许。
    /// Release 构建禁止把 Mock 数据当作正式业务数据返回，失败时返回空结果，
    /// 由上层展示真实错误状态（完整错误 UI 在 BDA-11 iOS V2 收敛时落地）。
    #if DEBUG
    private static let mockFallbackEnabled = true
    #else
    private static let mockFallbackEnabled = false
    #endif

    init(client: APIClient) {
        self.client = client
    }

    func fetchProducts() async -> [Product] {
        await fetchList(path: "/api/v2/products/", fallback: MockData.products)
    }

    func fetchCustomers() async -> [Customer] {
        await fetchList(path: "/api/v2/customers/", fallback: MockData.customers)
    }

    func fetchSuppliers() async -> [Supplier] {
        await fetchList(path: "/api/v2/suppliers/", fallback: MockData.suppliers)
    }

    func fetchPurchaseOrders() async -> [PurchaseOrder] {
        do {
            let envelope = try await client.request(
                path: "/api/v2/purchases/",
                responseType: APIEnvelope<APIListData<PurchaseOrder>>.self
            )
            guard envelope.success, let page = envelope.data else {
                throw APIError.server(envelope.message)
            }
            return page.items
        } catch {
            if Self.mockFallbackEnabled { return MockData.purchaseOrders }
            return []
        }
    }

    func fetchSalesOrders() async -> [SalesOrder] {
        do {
            let envelope = try await client.request(
                path: "/api/v2/sales/",
                responseType: APIEnvelope<APIListData<SalesOrder>>.self
            )
            guard envelope.success, let page = envelope.data else {
                throw APIError.server(envelope.message)
            }
            return page.items
        } catch {
            if Self.mockFallbackEnabled { return MockData.salesOrders }
            return []
        }
    }

    func fetchInventoryItems() async -> [InventoryItem] {
        do {
            let envelope = try await client.request(
                path: "/api/v2/inventory/stocks/",
                responseType: APIEnvelope<APIListData<InventoryItem>>.self
            )
            guard envelope.success, let page = envelope.data else {
                throw APIError.server(envelope.message)
            }
            return page.items
        } catch {
            if Self.mockFallbackEnabled { return MockData.inventoryItems }
            return []
        }
    }

    func fetchEmployees() async -> [Employee] {
        await fetchList(path: "/api/v2/system/staff", fallback: MockData.employees)
    }

    func fetchPermissionGroups() async -> [PermissionGroup] {
        do {
            let envelope = try await client.request(
                path: "/api/v2/system/roles",
                responseType: APIEnvelope<APIListData<PermissionGroup>>.self
            )
            guard envelope.success, let page = envelope.data else {
                throw APIError.server(envelope.message)
            }
            return page.items
        } catch {
            if Self.mockFallbackEnabled { return MockData.permissionGroups }
            return []
        }
    }

    func fetchMobileNavigation() async throws -> MobileNavigationPayload {
        let envelope = try await client.request(
            path: "/api/v2/navigation?platform=mobile",
            cachePolicy: .reloadIgnoringLocalCacheData,
            responseType: APIEnvelope<MobileNavigationPayload>.self
        )
        guard envelope.success, let navigation = envelope.data else {
            throw APIError.server(envelope.message)
        }
        return navigation
    }

    func fetchMobileHome() async throws -> MobileHomePayload {
        let envelope = try await client.request(
            path: "/api/v2/mobile/home",
            headers: ["Cache-Control": "no-cache"],
            cachePolicy: .reloadIgnoringLocalCacheData,
            responseType: APIEnvelope<MobileHomePayload>.self
        )
        guard envelope.success, let home = envelope.data else {
            throw APIError.server(envelope.message)
        }
        return home
    }

    private func fetchList<T: Decodable>(path: String, fallback: [T]) async -> [T] {
        do {
            let envelope = try await client.request(
                path: path,
                responseType: APIEnvelope<APIListData<T>>.self
            )
            if let data = envelope.data { return data.items }
            if Self.mockFallbackEnabled { return fallback }
            return []
        } catch {
            if Self.mockFallbackEnabled { return fallback }
            return []
        }
    }

    // MARK: - 带过滤的列表
    func fetchPurchaseOrders(status: String? = nil) async -> [PurchaseOrder] {
        var path = "/api/v2/purchases/"
        if let status { path += "?status=\(status)" }
        return await fetchList(path: path, fallback: MockData.purchaseOrders)
    }

    func fetchSalesOrders(status: String? = nil) async -> [SalesOrder] {
        var path = "/api/v2/sales/"
        if let status { path += "?status=\(status)" }
        return await fetchList(path: path, fallback: MockData.salesOrders)
    }

    // MARK: - 详情（真实调用，失败上抛，由页面展示错误）
    func fetchPurchaseDetail(id: Int) async throws -> PurchaseDetailResponse {
        try await client.request(
            path: "/api/v2/purchases/\(id)/",
            responseType: APIEnvelope<PurchaseDetailResponse>.self
        ).unwrap()
    }

    func fetchSalesDetail(id: Int) async throws -> SalesOrderDetailResponse {
        try await client.request(
            path: "/api/v2/sales/\(id)/",
            responseType: APIEnvelope<SalesOrderDetailResponse>.self
        ).unwrap()
    }

    // MARK: - 采购写操作
    func createPurchase(_ body: PurchaseCreateBody) async throws -> PurchaseOrder {
        try await client.request(
            path: "/api/v2/purchases/",
            method: "POST",
            body: body,
            responseType: APIEnvelope<WrappedItem<PurchaseOrder>>.self
        ).unwrap().item
    }

    func intakePurchaseBottle(id: Int, itemId: Int, bottleCodes: [String]) async throws -> BottleIntakeResult {
        struct Body: Encodable { let item_id: Int; let bottle_codes: [String] }
        return try await client.request(
            path: "/api/v2/purchases/\(id)/bottle-intake/",
            method: "POST",
            body: Body(item_id: itemId, bottle_codes: bottleCodes),
            responseType: APIEnvelope<BottleIntakeResult>.self
        ).unwrap()
    }

    func purchaseAction(id: Int, action: String) async throws -> StatusTransitionResponse {
        try await client.request(
            path: "/api/v2/purchases/\(id)/\(action)/",
            method: "POST",
            responseType: APIEnvelope<StatusTransitionResponse>.self
        ).unwrap()
    }

    // MARK: - 销售写操作
    func createSales(_ body: SalesCreateBody) async throws -> SalesOrder {
        try await client.request(
            path: "/api/v2/sales/create/",
            method: "POST",
            body: body,
            responseType: APIEnvelope<WrappedItem<SalesOrder>>.self
        ).unwrap().item
    }

    func updateSalesBottleCodes(id: Int, items: [SalesCreateItem]) async throws -> SalesOrder {
        struct Body: Encodable { let items: [SalesCreateItem] }
        return try await client.request(
            path: "/api/v2/sales/\(id)/update/",
            method: "PATCH",
            body: Body(items: items),
            responseType: APIEnvelope<WrappedItem<SalesOrder>>.self
        ).unwrap().item
    }

    func salesAction(id: Int, action: String) async throws -> StatusTransitionResponse {
        try await client.request(
            path: "/api/v2/sales/\(id)/\(action)/",
            method: "POST",
            responseType: APIEnvelope<StatusTransitionResponse>.self
        ).unwrap()
    }

    // MARK: - 追溯
    func fetchTraceabilityBottle(code: String) async throws -> TraceabilityBottle {
        try await client.request(
            path: "/api/v2/traceability/bottle/\(code)/",
            responseType: APIEnvelope<TraceabilityBottle>.self
        ).unwrap()
    }

    func fetchTraceabilityBox(code: String) async throws -> TraceabilityBox {
        try await client.request(
            path: "/api/v2/traceability/box/\(code)/",
            responseType: APIEnvelope<TraceabilityBox>.self
        ).unwrap()
    }
}
