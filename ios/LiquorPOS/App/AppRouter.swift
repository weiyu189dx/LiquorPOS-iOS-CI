import SwiftUI

enum AppTab: Hashable {
    case home
    case baseData
    case purchase
    case sales
    case inventory
    case system
    case account
}

/// P3 #21：统一导航路由枚举。
/// 所有跨页面跳转都收敛到 `AppRoute`，由 `RootContainerView` 的
/// `navigationDestination(for:)` 统一构建目标视图，避免散落的 `NavigationLink(destination:)`。
/// 由于部分关联值（PurchaseOrder / SalesOrder / InventoryItem 等）未遵守 Hashable，
/// 这里手写 `==` / `hash(into:)`，仅用稳定的标识字段参与哈希，保证导航栈正确。
enum AppRoute: Hashable {
    case products
    case customers
    case suppliers
    case employees
    case permissions
    case purchaseList
    case purchaseForm
    case purchaseDetail(PurchaseOrder)
    case purchaseIntake(orderId: Int, items: [PurchaseItem])
    case salesList
    case salesForm(SalesOrder?)
    case salesDetail(SalesOrder)
    case inventoryList
    case inventoryDetail(InventoryItem)
    case approvals
    case scan
    case traceability
    case bootstrapAdmin(String)
    case register(String)

    private var tag: Int {
        switch self {
        case .products: return 1
        case .customers: return 2
        case .suppliers: return 3
        case .employees: return 4
        case .permissions: return 5
        case .purchaseList: return 6
        case .purchaseForm: return 7
        case .purchaseDetail: return 8
        case .purchaseIntake: return 9
        case .salesList: return 10
        case .salesForm: return 11
        case .salesDetail: return 12
        case .inventoryList: return 13
        case .inventoryDetail: return 14
        case .approvals: return 15
        case .scan: return 16
        case .traceability: return 17
        case .bootstrapAdmin: return 18
        case .register: return 19
        }
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(tag)
        switch self {
        case .purchaseDetail(let order): hasher.combine(order.id)
        case .purchaseIntake(let orderId, _): hasher.combine(orderId)
        case .salesDetail(let order): hasher.combine(order.id)
        case .salesForm(let order): hasher.combine(order?.id ?? 0)
        case .inventoryDetail(let item): hasher.combine(item.productName)
        case .bootstrapAdmin(let url): hasher.combine(url)
        case .register(let url): hasher.combine(url)
        default: break
        }
    }

    static func == (lhs: AppRoute, rhs: AppRoute) -> Bool {
        switch (lhs, rhs) {
        case (.products, .products), (.customers, .customers), (.suppliers, .suppliers),
             (.employees, .employees), (.permissions, .permissions), (.purchaseList, .purchaseList),
             (.purchaseForm, .purchaseForm), (.salesList, .salesList), (.inventoryList, .inventoryList),
             (.approvals, .approvals), (.scan, .scan), (.traceability, .traceability):
            return true
        case (.purchaseDetail(let a), .purchaseDetail(let b)): return a.id == b.id
        case (.purchaseIntake(let a, _), .purchaseIntake(let b, _)): return a == b
        case (.salesDetail(let a), .salesDetail(let b)): return a.id == b.id
        case (.salesForm(let a), .salesForm(let b)): return a?.id == b?.id
        case (.inventoryDetail(let a), .inventoryDetail(let b)): return a.productName == b.productName
        case (.bootstrapAdmin(let a), .bootstrapAdmin(let b)): return a == b
        case (.register(let a), .register(let b)): return a == b
        default: return false
        }
    }
}

/// 根据路由构建目标视图。所有目标视图统一注入 `authSession` 环境对象，
/// 与改造前的隐式环境传递保持一致。
@ViewBuilder
func appRouteDestination(_ route: AppRoute, authSession: AuthSession) -> some View {
    switch route {
    case .products: ProductsListView().environmentObject(authSession)
    case .customers: CustomersListView().environmentObject(authSession)
    case .suppliers: SuppliersListView().environmentObject(authSession)
    case .employees: EmployeesListView().environmentObject(authSession)
    case .permissions: PermissionsListView().environmentObject(authSession)
    case .purchaseList: PurchaseListView().environmentObject(authSession)
    case .purchaseForm: PurchaseFormView().environmentObject(authSession)
    case .purchaseDetail(let order): PurchaseDetailView(order: order).environmentObject(authSession)
    case .purchaseIntake(let orderId, let items): PurchaseIntakeView(orderId: orderId, items: items).environmentObject(authSession)
    case .salesList: SalesListView().environmentObject(authSession)
    case .salesForm(let order): SalesFormView(order: order).environmentObject(authSession)
    case .salesDetail(let order): SalesDetailView(order: order).environmentObject(authSession)
    case .inventoryList: InventoryListView().environmentObject(authSession)
    case .inventoryDetail(let item): InventoryDetailView(item: item).environmentObject(authSession)
    case .approvals: ApprovalsView().environmentObject(authSession)
    case .scan: ScanHubView().environmentObject(authSession)
    case .traceability: TraceabilityView().environmentObject(authSession)
    case .bootstrapAdmin(let url): BootstrapAdminView(baseURL: url).environmentObject(authSession)
    case .register(let url): RegisterView(baseURL: url).environmentObject(authSession)
    }
}

final class AppRouter: ObservableObject {
    @Published var selectedTab: AppTab = .home

    // P3 #21：每个 Tab 独立的导航栈，避免跨 Tab 共用一个 path 导致跳转错乱。
    @Published var homePath = NavigationPath()
    @Published var baseDataPath = NavigationPath()
    @Published var purchasePath = NavigationPath()
    @Published var salesPath = NavigationPath()
    @Published var inventoryPath = NavigationPath()
    @Published var accountPath = NavigationPath()
    @Published var authPath = NavigationPath()

    /// 回到首页并清空所有导航栈（退出登录 / 重新加载权限时调用）。
    func goHome() {
        selectedTab = .home
        clearAllPaths()
    }

    /// 程序化导航：先切到对应的 Tab，再把路由压入该 Tab 的导航栈。
    /// 适用于深链、推送点击、快捷入口等场景。
    func navigate(to route: AppRoute) {
        switch route {
        case .products, .customers, .suppliers:
            selectedTab = .baseData; baseDataPath.append(route)
        case .employees, .permissions:
            selectedTab = .account; accountPath.append(route)
        case .purchaseList, .purchaseForm, .purchaseDetail, .purchaseIntake:
            selectedTab = .purchase; purchasePath.append(route)
        case .salesList, .salesForm, .salesDetail:
            selectedTab = .sales; salesPath.append(route)
        case .inventoryList, .inventoryDetail:
            selectedTab = .inventory; inventoryPath.append(route)
        case .approvals, .scan, .traceability:
            selectedTab = .home; homePath.append(route)
        case .bootstrapAdmin, .register:
            authPath.append(route)
        }
    }

    private func clearAllPaths() {
        homePath = NavigationPath()
        baseDataPath = NavigationPath()
        purchasePath = NavigationPath()
        salesPath = NavigationPath()
        inventoryPath = NavigationPath()
        accountPath = NavigationPath()
        authPath = NavigationPath()
    }
}
