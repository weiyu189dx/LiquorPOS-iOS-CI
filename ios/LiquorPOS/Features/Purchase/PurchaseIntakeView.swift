import SwiftUI

struct PurchaseIntakeView: View {
    let orderId: Int
    let items: [PurchaseItem]
    @EnvironmentObject private var authSession: AuthSession
    @State private var selectedItem: PurchaseItem?
    @State private var input = ""
    @State private var scannedCodes: [String] = []
    @State private var showScanner = false
    @State private var busy = false
    @State private var error: String?
    @State private var lastCount: Int?

    var body: some View {
        content
            .navigationTitle("录入瓶码")
            .sheet(isPresented: $showScanner) {
                BarcodeScannerView { code in
                    let t = code.trimmingCharacters(in: .whitespacesAndNewlines)
                    showScanner = false
                    guard !t.isEmpty else { return }
                    input = t
                    addCode()
                }
                .ignoresSafeArea()
            }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let error {
                    LPErrorView(title: "录码失败", message: error, retry: {})
                        .padding(16)
                }
                LPFormSection(title: "选择商品") {
                    Picker("商品", selection: $selectedItem) {
                        Text("请选择").tag(PurchaseItem?.none)
                        ForEach(items) { it in
                            Text(it.productName).tag(PurchaseItem?.some(it))
                        }
                    }
                    .pickerStyle(.menu)
                }
                LPFormSection(title: "录入瓶码") {
                    HStack {
                        TextField("输入瓶码", text: $input)
                            .textFieldStyle(.roundedBorder)
                        Button("扫码") { showScanner = true }
                        Button("添加") { addCode() }
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(scannedCodes, id: \.self) { c in
                                Text(c)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.white)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    if let lastCount {
                        Text("本次已录入：\(lastCount)")
                            .font(.caption)
                            .foregroundStyle(LPTheme.Colors.mutedText)
                    }
                }
            }
            .padding(16)
        }
        .background(LPTheme.Colors.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            LPBottomActionBar {
                Button(busy ? "提交中..." : "提交录码") { Task { await submit() } }
                    .buttonStyle(.borderedProminent)
            }
        }
    }

    private func addCode() {
        let t = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        scannedCodes.append(t)
        input = ""
    }

    private func submit() async {
        guard let item = selectedItem else { error = "请选择商品"; return }
        guard !scannedCodes.isEmpty else { error = "请先录入瓶码"; return }
        busy = true
        defer { busy = false }
        error = nil
        do {
            let result = try await authSession.repository.intakePurchaseBottle(
                id: orderId, itemId: item.id, bottleCodes: scannedCodes
            )
            lastCount = result.count
            scannedCodes = []
        } catch let e as APIError {
            error = e.errorDescription
        } catch {
            self.error = "录码失败"
        }
    }
}
