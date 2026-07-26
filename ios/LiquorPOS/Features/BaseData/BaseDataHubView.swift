import SwiftUI

struct BaseDataHubView: View {
    let visibleMenuCodes: Set<String>

    var body: some View {
        List {
            if visibleMenuCodes.contains("master.products") {
                NavigationLink("商品管理", value: AppRoute.products)
            }
            if visibleMenuCodes.contains("master.customers") {
                NavigationLink("客户管理", value: AppRoute.customers)
            }
            if visibleMenuCodes.contains("master.suppliers") {
                NavigationLink("供应商管理", value: AppRoute.suppliers)
            }
        }
        .navigationTitle("基础资料")
        .accessibilityIdentifier("baseDataScreen")
    }
}

struct ProductsListView: View {
    @EnvironmentObject private var authSession: AuthSession
    @State private var rows: [Product] = []

    var body: some View {
        List(rows) { row in
            VStack(alignment: .leading) {
                Text(row.name)
                Text("\(row.code) | \(row.unit)")
                    .font(.caption)
                    .foregroundStyle(LPTheme.Colors.mutedText)
            }
        }
        .navigationTitle("商品管理")
        .task {
            rows = await authSession.repository.fetchProducts()
        }
    }
}

struct CustomersListView: View {
    @EnvironmentObject private var authSession: AuthSession
    @State private var rows: [Customer] = []

    var body: some View {
        List(rows) { row in
            Text(row.name)
        }
        .navigationTitle("客户管理")
        .task {
            rows = await authSession.repository.fetchCustomers()
        }
    }
}

struct SuppliersListView: View {
    @EnvironmentObject private var authSession: AuthSession
    @State private var rows: [Supplier] = []

    var body: some View {
        List(rows) { row in
            Text(row.name)
        }
        .navigationTitle("供应商管理")
        .task {
            rows = await authSession.repository.fetchSuppliers()
        }
    }
}
