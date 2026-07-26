import SwiftUI

struct LPLoadingView: View {
    let title: String

    var body: some View {
        VStack(spacing: LPTheme.Spacing.md) {
            ProgressView()
            Text(title)
                .foregroundStyle(LPTheme.Colors.mutedText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(LPTheme.Colors.background)
    }
}
