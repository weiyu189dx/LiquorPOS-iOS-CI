import SwiftUI

struct InventoryListView: View {
    @EnvironmentObject private var authSession: AuthSession
    @State private var items: [InventoryItem] = []

    var body: some View {
        List(items) { item in
            NavigationLink(value: AppRoute.inventoryDetail(item)) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(item.productName).font(.headline)
                    HStack {
                        Text("可用码 \(item.availableCodes)")
                        Text("已分配 \(item.reservedCodes)")
                        Text("已售 \(item.soldCodes)")
                    }
                    .font(.subheadline)
                    .foregroundStyle(LPTheme.Colors.mutedText)
                }
            }
        }
        .navigationTitle("库存管理")
        .accessibilityIdentifier("inventoryListScreen")
        .task {
            items = await authSession.repository.fetchInventoryItems()
        }
    }
}

struct InventoryDetailView: View {
    let item: InventoryItem

    var body: some View {
        Form {
            Section("库存") {
                LabeledContent("商品", value: item.productName)
                LabeledContent("总码池", value: "\(item.totalCodes)")
                LabeledContent("可用码", value: "\(item.availableCodes)")
                LabeledContent("已分配码", value: "\(item.reservedCodes)")
                LabeledContent("已售码", value: "\(item.soldCodes)")
            }
        }
        .navigationTitle("库存详情")
    }
}
