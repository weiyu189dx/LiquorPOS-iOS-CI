import SwiftUI

struct RootContainerView: View {
    @EnvironmentObject private var authSession: AuthSession
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        Group {
            switch authSession.state {
            case .loading:
                LPLoadingView(title: "正在恢复会话")
            case .signedOut:
                NavigationStack(path: $router.authPath) {
                    LoginView()
                }
                .navigationDestination(for: AppRoute.self) { route in
                    appRouteDestination(route, authSession: authSession)
                }
            case .signedIn:
                MainTabView()
            }
        }
        .toastHost(toast: $authSession.toast)
    }
}

private struct MainTabView: View {
    @EnvironmentObject private var authSession: AuthSession
    @EnvironmentObject private var router: AppRouter
    @Environment(\.scenePhase) private var scenePhase
    @State private var navigation: MobileNavigationPayload?
    @State private var mobileHome: MobileHomePayload?
    @State private var loadingNavigation = true

    var body: some View {
        Group {
            if loadingNavigation {
                LPLoadingView(title: "正在加载功能权限")
            } else {
                authorizedTabs
            }
        }
        .task {
            await refreshNavigation()
        }
        .onChange(of: scenePhase) { phase in
            guard phase == .active else { return }
            Task { await refreshNavigation() }
        }
    }

    private var menuCodes: Set<String> {
        navigation?.visibleMenuCodes ?? []
    }

    private var authorizedTabs: some View {
        TabView(selection: $router.selectedTab) {
            tabStack(path: $router.homePath) {
                HomeView(quickActions: mobileHome?.quickActions ?? [])
            }
            .tabItem {
                Label("首页", systemImage: "house")
            }
            .tag(AppTab.home)

            if menuCodes.contains("master") {
                tabStack(path: $router.baseDataPath) {
                    BaseDataHubView(visibleMenuCodes: menuCodes)
                }
                .tabItem {
                    Label("基础资料", systemImage: "square.grid.2x2")
                }
                .tag(AppTab.baseData)
            }

            if menuCodes.contains("purchases") {
                tabStack(path: $router.purchasePath) {
                    PurchaseListView()
                }
                .tabItem {
                    Label("采购", systemImage: "cart")
                }
                .tag(AppTab.purchase)
            }

            if menuCodes.contains("sales") {
                tabStack(path: $router.salesPath) {
                    SalesListView()
                }
                .tabItem {
                    Label("销售", systemImage: "bag")
                }
                .tag(AppTab.sales)
            }

            if menuCodes.contains("inventory") {
                tabStack(path: $router.inventoryPath) {
                    InventoryListView()
                }
                .tabItem {
                    Label("库存", systemImage: "archivebox")
                }
                .tag(AppTab.inventory)
            }

            tabStack(path: $router.accountPath) {
                AccountView()
            }
            .tabItem {
                Label("我的", systemImage: "person.crop.circle")
            }
            .tag(AppTab.account)
        }
        .tint(LPTheme.Colors.primary)
    }

    /// 统一的导航栈构造器：绑定路由栈并挂接 `AppRoute` 的目标构建器。
    private func tabStack(path: Binding<NavigationPath>, @ViewBuilder content: () -> some View) -> some View {
        NavigationStack(path: path) {
            content()
        }
        .navigationDestination(for: AppRoute.self) { route in
            appRouteDestination(route, authSession: authSession)
        }
    }

    private func refreshNavigation() async {
        loadingNavigation = true
        navigation = nil
        mobileHome = nil
        defer { loadingNavigation = false }
        do {
            async let navigationRequest = authSession.repository.fetchMobileNavigation()
            async let homeRequest = authSession.repository.fetchMobileHome()
            let (freshNavigation, freshHome) = try await (navigationRequest, homeRequest)
            guard freshNavigation.permissionVersion == freshHome.permissionVersion else {
                throw APIError.server("权限已变化，请重新加载")
            }
            navigation = freshNavigation
            mobileHome = freshHome
            router.selectedTab = .home
        } catch {
            navigation = nil
            mobileHome = nil
            authSession.toast = LPToast(message: "功能权限加载失败", style: .error)
        }
    }
}
