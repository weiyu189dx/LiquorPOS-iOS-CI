import SwiftUI

@main
struct LiquorPOSApp: App {
    @StateObject private var authSession = AuthSession()
    @StateObject private var router = AppRouter()

    /// 启动时应用来自 UI 测试 / CI 的启动参数覆盖（如 -apiBaseURL:）。
    /// 仅用于自动化测试，不影响生产环境的默认地址。
    init() {
        TokenStore().applyLaunchOverrides()
    }

    var body: some Scene {
        WindowGroup {
            RootContainerView()
                .environmentObject(authSession)
                .environmentObject(router)
                .task {
                    await authSession.restore()
                }
        }
    }
}
