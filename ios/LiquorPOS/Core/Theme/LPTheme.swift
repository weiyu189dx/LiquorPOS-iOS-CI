import SwiftUI

enum LPTheme {
    enum Colors {
        static let primary = Color(red: 0.15, green: 0.40, blue: 0.95)
        static let success = Color(red: 0.14, green: 0.64, blue: 0.36)
        static let warning = Color(red: 0.92, green: 0.62, blue: 0.14)
        static let danger = Color(red: 0.86, green: 0.23, blue: 0.23)
        static let background = Color(red: 0.96, green: 0.97, blue: 0.99)
        static let card = Color.white
        static let border = Color(red: 0.87, green: 0.89, blue: 0.93)
        static let mutedText = Color(red: 0.43, green: 0.47, blue: 0.55)
        /// 一级文本色（主文本）。此前缺失，HomeView 引用 LPTheme.Colors.text 编译失败。
        static let text = Color(red: 0.15, green: 0.18, blue: 0.22)

        /// BDA-11: backend-owned status tone → color. Mirrors the Harmony
        /// ``toneColor`` mapping so both clients render identical status visuals.
        static func toneColor(_ tone: String?) -> Color {
            switch tone?.lowercased() {
            case "info": return primary
            case "warning": return warning
            case "success": return success
            case "danger": return danger
            case "neutral": return Color(red: 0.55, green: 0.58, blue: 0.62)
            default: return Color(red: 0.55, green: 0.58, blue: 0.62)
            }
        }
    }

    enum Spacing {
        static let xs: CGFloat = 6
        static let sm: CGFloat = 10
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
    }
}
