import SwiftUI

struct LPFormSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: LPTheme.Spacing.md) {
            Text(title)
                .font(.headline)
            content
        }
        .padding(16)
        .background(LPTheme.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(LPTheme.Colors.border, lineWidth: 1)
        )
    }
}
