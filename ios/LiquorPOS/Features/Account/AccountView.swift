import SwiftUI

struct AccountView: View {
    @EnvironmentObject private var authSession: AuthSession

    var body: some View {
        Form {
            if let user = authSession.currentUser {
                Section("账号") {
                    LabeledContent("姓名", value: user.displayName)
                    LabeledContent("角色", value: user.roles.isEmpty ? "未分配" : user.roles.joined(separator: "、"))
                }
            }

            Section("企业管理") {
                NavigationLink("员工管理", value: AppRoute.employees)
                NavigationLink("权限管理", value: AppRoute.permissions)
            }

            Section {
                Button("退出登录", role: .destructive) {
                    authSession.logout()
                }
            }
        }
        .navigationTitle("我的账号")
        .accessibilityIdentifier("accountScreen")
    }
}
