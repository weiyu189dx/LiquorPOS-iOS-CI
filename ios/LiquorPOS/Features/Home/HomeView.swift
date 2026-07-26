import SwiftUI

struct HomeView: View {
    let quickActions: [MobileQuickAction]

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        ScrollView {
            content
                .padding(16)
        }
        .background(LPTheme.Colors.background.ignoresSafeArea())
        .navigationTitle("首页")
        .accessibilityIdentifier("homeScreen")
    }

    // 把整段 body 拆成多个独立的 some View 子表达式，避免 Swift 类型检查器
    // 在单一超大表达式上超时（"unable to type-check this expression in reasonable time"）。
    @ViewBuilder
    private var content: some View {
        if quickActions.isEmpty {
            emptyState
        } else {
            LPFormSection(title: "快捷功能") {
                quickActionsGrid
            }
        }
    }

    private var emptyState: some View {
        Text("当前角色暂无可用快捷功能")
            .font(.subheadline)
            .foregroundStyle(LPTheme.Colors.mutedText)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var quickActionsGrid: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(Array(quickActions.prefix(8))) { action in
                actionCell(action)
            }
        }
    }

    @ViewBuilder
    private func actionCell(_ action: MobileQuickAction) -> some View {
        let route = route(for: action)
        if let route {
            NavigationLink(value: route) {
                actionLabel(action)
            }
        } else {
            actionLabel(action)
                .opacity(0.5)
        }
    }

    private func actionLabel(_ action: MobileQuickAction) -> some View {
        VStack(spacing: 8) {
            Image(systemName: systemIcon(for: action.icon))
                .font(.title2)
                .foregroundStyle(LPTheme.Colors.primary)
            Text(action.name)
                .font(.caption)
                .foregroundStyle(LPTheme.Colors.text)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, minHeight: 76)
        .background(LPTheme.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(LPTheme.Colors.border, lineWidth: 1)
        )
    }

    /// 将首页快捷功能映射到统一的 `AppRoute`（保留原 first-match 行为）。
    private func route(for action: MobileQuickAction) -> AppRoute? {
        switch action.code {
        case "sales_create": return .salesForm(nil)
        case "sales_approve": return .salesList
        case "purchase_create": return .purchaseForm
        case "purchase_approve": return .purchaseList
        case "inventory_lookup": return .inventoryList
        case "product_scan": return .scan
        case "traceability": return .traceability
        default: return nil
        }
    }

    private func systemIcon(for icon: String) -> String {
        switch icon {
        case "cart": return "cart"
        case "sale": return "bag"
        case "approve": return "checkmark.seal"
        case "purchase": return "shippingbox"
        case "inventory": return "archivebox"
        case "receipt": return "banknote"
        case "scan": return "barcode.viewfinder"
        default: return "square.grid.2x2"
        }
    }
}
