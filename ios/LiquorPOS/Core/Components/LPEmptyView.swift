import SwiftUI

struct LPEmptyView: View {
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: LPTheme.Spacing.sm) {
            Image(systemName: "tray")
                .font(.system(size: 28))
                .foregroundStyle(LPTheme.Colors.mutedText)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(LPTheme.Colors.mutedText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(LPTheme.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(LPTheme.Colors.border, lineWidth: 1)
        )
    }
}
