import SwiftUI

struct ScanHubView: View {
    @State private var manualCode = ""
    @State private var presentScanner = false
    @State private var navigatePresented = false
    @State private var targetCode = ""

    var body: some View {
        VStack(spacing: 16) {
            LPFormSection(title: "扫码") {
                Button("打开摄像头扫码") {
                    presentScanner = true
                }
                .buttonStyle(.borderedProminent)

                TextField("手动输入瓶码 / 箱码", text: $manualCode)
                    .textFieldStyle(.roundedBorder)

                Button("查询追溯") {
                    let trimmed = manualCode.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    targetCode = trimmed
                    navigatePresented = true
                }
                .frame(maxWidth: .infinity)

                if !targetCode.isEmpty {
                    Text("已定位：\(targetCode)")
                        .font(.footnote)
                        .foregroundStyle(LPTheme.Colors.mutedText)
                }
            }
            Spacer()
        }
        .padding(16)
        .background(LPTheme.Colors.background.ignoresSafeArea())
        .navigationTitle("扫码")
        .navigationDestination(isPresented: $navigatePresented) {
            TraceabilityResultView(code: targetCode)
        }
        .sheet(isPresented: $presentScanner) {
            BarcodeScannerView { code in
                let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
                presentScanner = false
                guard !trimmed.isEmpty else { return }
                targetCode = trimmed
                navigatePresented = true
            }
            .ignoresSafeArea()
        }
    }
}
