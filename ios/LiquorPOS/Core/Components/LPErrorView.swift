import SwiftUI

struct LPErrorView: View {
    let title: String
    let message: String
    var retryTitle: String = "重试"
    var retry: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: LPTheme.Spacing.sm) {
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(LPTheme.Colors.mutedText)
            if let retry {
                Button(retryTitle, action: retry)
                    .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(LPTheme.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(LPTheme.Colors.border, lineWidth: 1)
        )
    }
}
