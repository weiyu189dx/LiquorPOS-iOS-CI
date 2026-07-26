import SwiftUI

struct TraceabilityResultView: View {
    let code: String
    @EnvironmentObject private var authSession: AuthSession
    @State private var bottle: TraceabilityBottle?
    @State private var box: TraceabilityBox?
    @State private var isBox = false
    @State private var error: String?
    @State private var loading = false

    var body: some View {
        content
            .navigationTitle("追溯结果")
            .task { await load() }
    }

    @ViewBuilder
    private var content: some View {
        if loading {
            LPLoadingView(title: "查询中")
        } else if let error {
            LPErrorView(title: "查询失败", message: error, retry: { Task { await load() } })
                .padding(16)
        } else if isBox, let box {
            boxContentView(box)
        } else if let bottle {
            bottleContentView(bottle)
        } else {
            LPEmptyView(title: "未找到追溯信息", message: "请确认瓶码 / 箱码是否正确")
                .padding(16)
        }
    }

    private func bottleContentView(_ b: TraceabilityBottle) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                LPFormSection(title: "瓶码信息") {
                    LabeledContent("瓶码", value: b.bottleCode)
                    LabeledContent("商品", value: b.productName)
                    LabeledContent("状态", value: b.statusLabel)
                    if let boxCode = b.boxCode { LabeledContent("所属箱码", value: boxCode) }
                }
                LPFormSection(title: "追溯链路") {
                    if b.traceChain.isEmpty {
                        Text("暂无链路记录").foregroundStyle(LPTheme.Colors.mutedText)
                    } else {
                        ForEach(b.traceChain, id: \.step) { node in
                            HStack {
                                Text(node.label).font(.subheadline)
                                Spacer()
                                if let date = node.date {
                                    Text(date).font(.caption).foregroundStyle(LPTheme.Colors.mutedText)
                                }
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(LPTheme.Colors.background.ignoresSafeArea())
    }

    private func boxContentView(_ box: TraceabilityBox) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                LPFormSection(title: "箱码信息") {
                    LabeledContent("箱码", value: box.boxCode)
                    LabeledContent("商品", value: box.productName)
                    LabeledContent("状态", value: box.statusLabel)
                    LabeledContent("瓶数", value: "\(box.bottleCount)")
                }
                LPFormSection(title: "箱内瓶码") {
                    ForEach(box.bottles, id: \.bottleCode) { b in
                        HStack {
                            Text(b.bottleCode)
                            Spacer()
                            Text(b.status).font(.caption).foregroundStyle(LPTheme.Colors.mutedText)
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(LPTheme.Colors.background.ignoresSafeArea())
    }

    private func load() async {
        loading = true
        defer { loading = false }
        error = nil
        bottle = nil
        box = nil
        do {
            bottle = try await authSession.repository.fetchTraceabilityBottle(code: code)
            isBox = false
        } catch {
            // 退化：尝试箱码追溯
            do {
                box = try await authSession.repository.fetchTraceabilityBox(code: code)
                isBox = true
            } catch let e2 as APIError {
                self.error = e2.errorDescription
            } catch {
                self.error = "查询失败"
            }
        }
    }
}
