import SwiftUI

struct TraceabilityView: View {
    @State private var code = ""
    @State private var presentScanner = false
    @State private var navigatePresented = false
    @State private var targetCode = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                LPFormSection(title: "瓶码 / 箱码追溯") {
                    HStack {
                        TextField("输入瓶码或箱码", text: $code)
                            .textFieldStyle(.roundedBorder)
                        Button("扫码") { presentScanner = true }
                    }
                    Button("查询追溯") {
                        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        targetCode = trimmed
                        navigatePresented = true
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(16)
        }
        .background(LPTheme.Colors.background.ignoresSafeArea())
        .navigationTitle("追溯查询")
        .navigationDestination(isPresented: $navigatePresented) {
            TraceabilityResultView(code: targetCode)
        }
        .sheet(isPresented: $presentScanner) {
            BarcodeScannerView { scanned in
                let trimmed = scanned.trimmingCharacters(in: .whitespacesAndNewlines)
                presentScanner = false
                guard !trimmed.isEmpty else { return }
                targetCode = trimmed
                navigatePresented = true
            }
            .ignoresSafeArea()
        }
    }
}
