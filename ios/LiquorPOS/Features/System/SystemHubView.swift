import SwiftUI

struct SystemHubView: View {
    var body: some View {
        List {
            NavigationLink("员工管理", value: AppRoute.employees)
            NavigationLink("权限管理", value: AppRoute.permissions)
        }
        .navigationTitle("系统管理")
    }
}

struct EmployeesListView: View {
    @EnvironmentObject private var authSession: AuthSession
    @State private var rows: [Employee] = []

    var body: some View {
        List(rows) { employee in
            VStack(alignment: .leading) {
                Text(employee.name).font(.headline)
                Text(employee.roleName).font(.subheadline)
            }
        }
        .navigationTitle("员工管理")
        .task {
            rows = await authSession.repository.fetchEmployees()
        }
    }
}

struct PermissionsListView: View {
    @EnvironmentObject private var authSession: AuthSession
    @State private var rows: [PermissionGroup] = []

    var body: some View {
        List(rows) { item in
            VStack(alignment: .leading) {
                Text(item.name).font(.headline)
                Text(item.description).font(.subheadline)
            }
        }
        .navigationTitle("权限管理")
        .task {
            rows = await authSession.repository.fetchPermissionGroups()
        }
    }
}
