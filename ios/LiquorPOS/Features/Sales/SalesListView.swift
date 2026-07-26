import SwiftUI

struct SalesListView: View {
    @EnvironmentObject private var authSession: AuthSession
    @State private var orders: [SalesOrder] = []

    var body: some View {
        list
            .navigationTitle("销售管理")
            .accessibilityIdentifier("salesListScreen")
            .task {
                orders = await authSession.repository.fetchSalesOrders()
            }
    }

    private var list: some View {
        List {
            Section {
                NavigationLink("新建销售单", value: AppRoute.salesForm(nil))
            }

            Section("销售单") {
                ForEach(orders) { order in
                    salesRow(order)
                }
            }
        }
    }

    private func salesRow(_ order: SalesOrder) -> some View {
        NavigationLink(value: AppRoute.salesDetail(order)) {
            VStack(alignment: .leading, spacing: 4) {
                Text(order.number).font(.headline)
                Text(order.customerName).font(.subheadline)
                HStack {
                    LPStatusBadge(
                        text: order.statusLabel ?? order.status,
                        color: LPTheme.Colors.toneColor(order.statusTone)
                    )
                    Spacer()
                    Text(order.createdAt)
                        .font(.caption)
                        .foregroundStyle(LPTheme.Colors.mutedText)
                }
            }
        }
    }
}

struct SalesFormView: View {
    var order: SalesOrder? = nil
    @EnvironmentObject private var authSession: AuthSession
    @Environment(\.dismiss) private var dismiss
    @State private var customers: [Customer] = []
    @State private var products: [Product] = []
    @State private var selectedCustomer: Customer?
    @State private var selectedProduct: Product?
    @State private var remark = ""
    @State private var quantity = "1"
    @State private var price = ""
    @State private var code = ""
    @State private var selectedCodes: [String] = []
    @State private var showScanner = false
    @State private var submitting = false
    @State private var error: String?

    var body: some View {
        form
            .navigationTitle(order == nil ? "新建销售单" : "绑定瓶码")
            .task {
                async let c = authSession.repository.fetchCustomers()
                async let p = authSession.repository.fetchProducts()
                customers = (try? await c) ?? []
                products = (try? await p) ?? []
                if let order, let items = order.items, let first = items.first {
                    selectedProduct = products.first { $0.id == first.productId }
                    quantity = "\(first.quantity)"
                    price = first.price
                    selectedCodes = first.bottleCodeList
                }
            }
            .sheet(isPresented: $showScanner) {
                BarcodeScannerView { scanned in
                    let t = scanned.trimmingCharacters(in: .whitespacesAndNewlines)
                    showScanner = false
                    guard !t.isEmpty else { return }
                    selectedCodes.append(t)
                }
                .ignoresSafeArea()
            }
    }

    private var form: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let error {
                    LPErrorView(title: "提交失败", message: error, retry: {})
                        .padding(16)
                }
                if order == nil {
                    LPFormSection(title: "基础信息") {
                        Picker("客户", selection: $selectedCustomer) {
                            Text("请选择").tag(Customer?.none)
                            ForEach(customers) { c in
                                Text(c.name).tag(Customer?.some(c))
                            }
                        }
                        .pickerStyle(.menu)
                        TextField("备注", text: $remark)
                            .textFieldStyle(.roundedBorder)
                    }
                }
                LPFormSection(title: "绑定码") {
                    Picker("商品", selection: $selectedProduct) {
                        Text("请选择").tag(Product?.none)
                        ForEach(products) { p in
                            Text(p.name).tag(Product?.some(p))
                        }
                    }
                    .pickerStyle(.menu)
                    HStack {
                        TextField("输入瓶码 / 箱码", text: $code)
                            .textFieldStyle(.roundedBorder)
                        Button("扫码") { showScanner = true }
                        Button("绑定") {
                            let t = code.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !t.isEmpty else { return }
                            selectedCodes.append(t); code = ""
                        }
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 12) {
                            ForEach(selectedCodes, id: \.self) { item in
                                HStack {
                                    Text(item).lineLimit(1)
                                    Spacer()
                                }
                                .padding(12)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(LPTheme.Colors.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            LPBottomActionBar {
                Button(submitting ? "提交中..." : (order == nil ? "创建销售单" : "保存绑码")) {
                    Task { await submit() }
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private func submit() async {
        guard let product = selectedProduct else { error = "请选择商品"; return }
        guard let q = Int(quantity), q > 0 else { error = "数量无效"; return }
        submitting = true
        defer { submitting = false }
        error = nil
        let item = SalesCreateItem(
            productId: product.id, quantity: q,
            price: price.isEmpty ? "0" : price, bottleCodes: selectedCodes
        )
        do {
            if let order {
                _ = try await authSession.repository.updateSalesBottleCodes(
                    id: order.id, items: [item]
                )
            } else {
                guard let customer = selectedCustomer else { error = "请选择客户"; return }
                _ = try await authSession.repository.createSales(
                    SalesCreateBody(customerId: customer.id, remark: remark, items: [item])
                )
            }
            dismiss()
        } catch let e as APIError {
            error = e.errorDescription
        } catch {
            self.error = "提交失败"
        }
    }
}

struct SalesDetailView: View {
    let order: SalesOrder
    @EnvironmentObject private var authSession: AuthSession
    @Environment(\.dismiss) private var dismiss
    @State private var detail: SalesOrderDetailResponse?
    @State private var loading = false
    @State private var error: String?
    @State private var actionError: String?

    private var actions: SalesOrderActions? { detail?.actions ?? order.actions }

    var body: some View {
        content
            .navigationTitle("销售详情")
            .task { await load() }
    }

    @ViewBuilder
    private var content: some View {
        if loading {
            LPLoadingView(title: "加载中")
        } else if let error {
            LPErrorView(title: "加载失败", message: error, retry: { Task { await load() } })
                .padding(16)
        } else if let detail {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let actionError {
                        LPErrorView(title: "操作失败", message: actionError, retry: {})
                    }
                    LPFormSection(title: "销售单") {
                        LabeledContent("单号", value: detail.item.number)
                        LabeledContent("客户", value: detail.item.customerName)
                        LabeledContent("状态", value: detail.item.statusLabel ?? detail.item.status)
                        LabeledContent("金额", value: "\(detail.item.totalAmount)")
                    }
                    if let items = detail.item.items, !items.isEmpty {
                        LPFormSection(title: "绑码进度") {
                            ForEach(items) { it in
                                let completed = it.bottleCodeList.count
                                let total = max(it.quantity, 1)
                                HStack {
                                    Text(it.productName)
                                    Spacer()
                                    Text("\(completed)/\(total)")
                                        .font(.caption)
                                        .foregroundStyle(LPTheme.Colors.mutedText)
                                }
                            }
                        }
                    }
                    if canBind {
                        LPFormSection(title: "操作") {
                            NavigationLink("绑定瓶码", value: AppRoute.salesForm(detail.item))
                        }
                    }
                }
                .padding(16)
            }
            .background(LPTheme.Colors.background.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) { actionBar }
        } else {
            LPEmptyView(title: "无数据", message: "未获取到销售单详情")
                .padding(16)
        }
    }

    private var actionBar: some View {
        LPBottomActionBar {
            HStack {
                if actions?.canSubmit == true {
                    Button("提交") { Task { await runAction("submit") } }
                }
                if actions?.canConfirm == true {
                    Button("审核") { Task { await runAction("confirm") } }
                        .buttonStyle(.borderedProminent)
                }
                if actions?.canReject == true {
                    Button("撤回", role: .destructive) { Task { await runAction("reject") } }
                }
                if actions?.canUnapprove == true {
                    Button("撤销审核") { Task { await runAction("unapprove") } }
                }
            }
        }
    }

    private var canBind: Bool {
        actions?.canEdit == true || order.status.lowercased() == "draft"
    }

    private func load() async {
        loading = true
        defer { loading = false }
        error = nil
        do {
            detail = try await authSession.repository.fetchSalesDetail(id: order.id)
        } catch let e as APIError {
            error = e.errorDescription
        } catch {
            self.error = "加载失败"
        }
    }

    private func runAction(_ action: String) async {
        actionError = nil
        do {
            _ = try await authSession.repository.salesAction(id: order.id, action: action)
            dismiss()
        } catch let e as APIError {
            actionError = e.errorDescription
        } catch {
            actionError = "操作失败"
        }
    }
}
