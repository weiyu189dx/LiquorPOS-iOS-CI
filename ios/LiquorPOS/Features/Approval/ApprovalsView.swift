import SwiftUI

struct ApprovalsView: View {
    @EnvironmentObject private var authSession: AuthSession
    @State private var purchases: [PurchaseOrder] = []
    @State private var sales: [SalesOrder] = []
    @State private var loading = false
    @State private var error: String?

    var body: some View {
        list
            .navigationTitle("待审核")
            .task { await load() }
    }

    @ViewBuilder
    private var list: some View {
        if loading {
            LPLoadingView(title: "加载中")
        } else if let error {
            LPErrorView(title: "加载失败", message: error, retry: { Task { await load() } })
                .padding(16)
        } else {
            List {
                Section("采购待审核") {
                    if purchases.isEmpty {
                        Text("暂无").foregroundStyle(LPTheme.Colors.mutedText)
                    }
                    ForEach(purchases) { order in
                        NavigationLink(value: AppRoute.purchaseDetail(order)) {
                            row(number: order.number, sub: order.supplierName, status: order.statusLabel ?? order.status, tone: order.statusTone)
                        }
                    }
                }
                Section("销售待审核") {
                    if sales.isEmpty {
                        Text("暂无").foregroundStyle(LPTheme.Colors.mutedText)
                    }
                    ForEach(sales) { order in
                        NavigationLink(value: AppRoute.salesDetail(order)) {
                            row(number: order.number, sub: order.customerName, status: order.statusLabel ?? order.status, tone: order.statusTone)
                        }
                    }
                }
            }
        }
    }

    private func row(number: String, sub: String, status: String, tone: String?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(number).font(.headline)
            Text(sub).font(.subheadline).foregroundStyle(LPTheme.Colors.mutedText)
            LPStatusBadge(text: status, color: LPTheme.Colors.toneColor(tone))
        }
    }

    private func load() async {
        loading = true
        defer { loading = false }
        error = nil
        async let p = authSession.repository.fetchPurchaseOrders(status: "submitted")
        async let s = authSession.repository.fetchSalesOrders(status: "submitted")
        do {
            purchases = try await p
            sales = try await s
        } catch {
            self.error = (error as? APIError)?.errorDescription ?? "加载失败"
        }
    }
}
