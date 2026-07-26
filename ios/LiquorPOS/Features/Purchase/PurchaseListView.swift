import SwiftUI

struct PurchaseListView: View {
    @EnvironmentObject private var authSession: AuthSession
    @State private var orders: [PurchaseOrder] = []

    var body: some View {
        list
            .navigationTitle("采购管理")
            .accessibilityIdentifier("purchaseListScreen")
            .task {
                orders = await authSession.repository.fetchPurchaseOrders()
            }
    }

    private var list: some View {
        List {
            Section {
                NavigationLink("新建采购单", value: AppRoute.purchaseForm)
            }

            Section("采购单") {
                ForEach(orders) { order in
                    purchaseRow(order)
                }
            }
        }
    }

    private func purchaseRow(_ order: PurchaseOrder) -> some View {
        NavigationLink(value: AppRoute.purchaseDetail(order)) {
            VStack(alignment: .leading, spacing: 4) {
                Text(order.number).font(.headline)
                Text(order.supplierName).font(.subheadline)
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

struct PurchaseFormView: View {
    @EnvironmentObject private var authSession: AuthSession
    @Environment(\.dismiss) private var dismiss
    @State private var suppliers: [Supplier] = []
    @State private var products: [Product] = []
    @State private var selectedSupplier: Supplier?
    @State private var selectedProduct: Product?
    @State private var remark = ""
    @State private var quantity = "1"
    @State private var price = ""
    @State private var bottleCode = ""
    @State private var codes: [String] = []
    @State private var showScanner = false
    @State private var submitting = false
    @State private var error: String?

    var body: some View {
        form
            .navigationTitle("新建采购单")
            .task {
                async let s = authSession.repository.fetchSuppliers()
                async let p = authSession.repository.fetchProducts()
                suppliers = (try? await s) ?? []
                products = (try? await p) ?? []
            }
            .sheet(isPresented: $showScanner) {
                BarcodeScannerView { code in
                    let t = code.trimmingCharacters(in: .whitespacesAndNewlines)
                    showScanner = false
                    guard !t.isEmpty else { return }
                    codes.append(t)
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
                LPFormSection(title: "基础信息") {
                    Picker("供应商", selection: $selectedSupplier) {
                        Text("请选择").tag(Supplier?.none)
                        ForEach(suppliers) { s in
                            Text(s.name).tag(Supplier?.some(s))
                        }
                    }
                    .pickerStyle(.menu)
                    TextField("备注", text: $remark)
                        .textFieldStyle(.roundedBorder)
                }
                LPFormSection(title: "商品与录码") {
                    Picker("商品", selection: $selectedProduct) {
                        Text("请选择").tag(Product?.none)
                        ForEach(products) { p in
                            Text(p.name).tag(Product?.some(p))
                        }
                    }
                    .pickerStyle(.menu)
                    HStack {
                        TextField("数量", text: $quantity).textFieldStyle(.roundedBorder)
                        TextField("单价", text: $price).textFieldStyle(.roundedBorder)
                    }
                    HStack {
                        TextField("输入瓶码", text: $bottleCode).textFieldStyle(.roundedBorder)
                        Button("扫码") { showScanner = true }
                        Button("录入") {
                            let t = bottleCode.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !t.isEmpty else { return }
                            codes.append(t); bottleCode = ""
                        }
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(codes, id: \.self) { c in
                                Text(c)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.white)
                                    .clipShape(Capsule())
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
                Button(submitting ? "提交中..." : "创建采购单") { Task { await submit() } }
                    .buttonStyle(.borderedProminent)
            }
        }
    }

    private func submit() async {
        guard let supplier = selectedSupplier else { error = "请选择供应商"; return }
        guard let product = selectedProduct else { error = "请选择商品"; return }
        guard let q = Int(quantity), q > 0 else { error = "数量无效"; return }
        submitting = true
        defer { submitting = false }
        error = nil
        let item = PurchaseCreateItem(
            productId: product.id, quantity: q,
            price: price.isEmpty ? "0" : price, remark: remark, bottleCodes: codes
        )
        do {
            _ = try await authSession.repository.createPurchase(
                PurchaseCreateBody(supplierId: supplier.id, remark: remark, items: [item])
            )
            dismiss()
        } catch let e as APIError {
            error = e.errorDescription
        } catch {
            self.error = "创建失败"
        }
    }
}

struct PurchaseDetailView: View {
    let order: PurchaseOrder
    @EnvironmentObject private var authSession: AuthSession
    @Environment(\.dismiss) private var dismiss
    @State private var detail: PurchaseDetailResponse?
    @State private var loading = false
    @State private var error: String?
    @State private var actionError: String?

    private var actions: PurchaseOrderActions? { detail?.actions ?? order.actions }

    var body: some View {
        content
            .navigationTitle("采购详情")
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
                    LPFormSection(title: "采购单") {
                        LabeledContent("单号", value: detail.item.number)
                        LabeledContent("供应商", value: detail.item.supplierName)
                        LabeledContent("状态", value: detail.item.statusLabel ?? detail.item.status)
                        if let total = detail.item.totalAmount {
                            LabeledContent("金额", value: total)
                        }
                    }
                    if let items = detail.item.items, !items.isEmpty {
                        LPFormSection(title: "录码进度") {
                            ForEach(items) { it in
                                let completed = it.bottleCodes.count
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
                    if canIntake {
                        LPFormSection(title: "操作") {
                            NavigationLink("录入瓶码", value: AppRoute.purchaseIntake(
                                orderId: detail.item.id,
                                items: detail.item.items ?? []
                            ))
                        }
                    }
                }
                .padding(16)
            }
            .background(LPTheme.Colors.background.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) { actionBar }
        } else {
            LPEmptyView(title: "无数据", message: "未获取到采购单详情")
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

    private var canIntake: Bool {
        actions?.canEdit == true || order.status.lowercased() == "draft"
    }

    private func load() async {
        loading = true
        defer { loading = false }
        error = nil
        do {
            detail = try await authSession.repository.fetchPurchaseDetail(id: order.id)
        } catch let e as APIError {
            error = e.errorDescription
        } catch {
            self.error = "加载失败"
        }
    }

    private func runAction(_ action: String) async {
        actionError = nil
        do {
            _ = try await authSession.repository.purchaseAction(id: order.id, action: action)
            dismiss()
        } catch let e as APIError {
            actionError = e.errorDescription
        } catch {
            actionError = "操作失败"
        }
    }
}
