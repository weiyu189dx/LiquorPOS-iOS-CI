import SwiftUI

struct LPToast: Equatable, Identifiable {
    enum Style {
        case success
        case error
        case info
    }

    let id = UUID()
    let message: String
    let style: Style
}

private struct LPToastHost: ViewModifier {
    @Binding var toast: LPToast?

    func body(content: Content) -> some View {
        ZStack(alignment: .top) {
            content
            if let toast {
                Text(toast.message)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(backgroundColor(for: toast.style))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .task(id: toast.id) {
                        try? await Task.sleep(for: .seconds(2))
                        await MainActor.run {
                            self.toast = nil
                        }
                    }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: toast != nil)
    }

    private func backgroundColor(for style: LPToast.Style) -> Color {
        switch style {
        case .success: return LPTheme.Colors.success
        case .error: return LPTheme.Colors.danger
        case .info: return LPTheme.Colors.primary
        }
    }
}

extension View {
    func toastHost(toast: Binding<LPToast?>) -> some View {
        modifier(LPToastHost(toast: toast))
    }
}
