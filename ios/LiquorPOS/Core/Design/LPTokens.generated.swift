// AUTO-GENERATED from design-tokens/tokens.json — do not edit by hand.
// Regenerate: python3 design-tokens/generate.py
import UIKit

extension UIColor {
    convenience init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: h).scanHexInt64(&int)
        let a: UInt64, r: UInt64, g: UInt64, b: UInt64
        switch h.count {
        case 8: (a, r, g, b) = ((int >> 24) & 0xff, (int >> 16) & 0xff, (int >> 8) & 0xff, int & 0xff)
        default: (a, r, g, b) = (255, (int >> 16) & 0xff, (int >> 8) & 0xff, int & 0xff)
        }
        self.init(red: CGFloat(r)/255, green: CGFloat(g)/255, blue: CGFloat(b)/255, alpha: CGFloat(a)/255)
    }
}

struct LPTextStyle {
    let size: CGFloat
    let weight: UIFont.Weight
    let lineHeight: CGFloat
}

struct LPShadow {
    let opacity: Double
    let radius: CGFloat
    let offsetY: CGFloat
}

enum LPTokens {
    enum Color {
        static let brand = UIColor(hex: "1F6FEB")
        static let success = UIColor(hex: "2BA471")
        static let warning = UIColor(hex: "E37318")
        static let error = UIColor(hex: "D54941")
        static let textPrimary = UIColor(hex: "1D2129")
        static let textSecondary = UIColor(hex: "4E5969")
        static let textDisabled = UIColor(hex: "C9CDD4")
        static let background = UIColor(hex: "F7F8FA")
        static let surface = UIColor(hex: "FFFFFF")
        static let border = UIColor(hex: "E5E6EB")
        static let disabledBg = UIColor(hex: "F2F3F5")
        static let mask = UIColor(red: 0.0/255, green: 0.0/255, blue: 0.0/255, alpha: 0.45)
        static let modalOverlay = UIColor(red: 0.0/255, green: 0.0/255, blue: 0.0/255, alpha: 0.45)
    }
    enum Typography {
        static let title = LPTextStyle(size: 20, weight: UIFont.Weight.bold, lineHeight: 28)
        static let heading = LPTextStyle(size: 17, weight: UIFont.Weight.semibold, lineHeight: 24)
        static let body = LPTextStyle(size: 15, weight: UIFont.Weight.regular, lineHeight: 22)
        static let subtitle = LPTextStyle(size: 13, weight: UIFont.Weight.regular, lineHeight: 18)
        static let caption = LPTextStyle(size: 11, weight: UIFont.Weight.regular, lineHeight: 16)
    }
    enum Radius {
        static let card = CGFloat(12)
        static let button = CGFloat(8)
        static let input = CGFloat(8)
        static let badge = CGFloat(4)
    }
    enum Spacing {
        static let pageMargin = CGFloat(16)
        static let sectionGap = CGFloat(20)
        static let listRow = CGFloat(12)
        static let itemGap = CGFloat(8)
    }
    enum Size {
        static let buttonHeight = CGFloat(44)
        static let formHeight = CGFloat(48)
        static let iconButton = CGFloat(40)
    }
    enum Icon {
        static let small = CGFloat(16)
        static let medium = CGFloat(20)
        static let large = CGFloat(24)
    }
    enum Density {
        static let listRowMinHeight = CGFloat(56)
        static let cellPaddingV = CGFloat(12)
    }
    enum Shadow {
        static let card = LPShadow(opacity: 0.08, radius: 8, offsetY: 2)
        static let modal = LPShadow(opacity: 0.16, radius: 16, offsetY: 6)
    }
    enum Animation {
        static let fast = Double(0.15)
        static let base = Double(0.25)
        static let slow = Double(0.35)
    }
    enum SafeArea {
        static let top = CGFloat(44)
        static let bottom = CGFloat(34)
        static let side = CGFloat(16)
    }
    enum Keyboard {
        static let avoidanceInset = CGFloat(8)
    }
    enum StatusColor {
        static let info = UIColor(hex: "1F6FEB")
        static let success = UIColor(hex: "2BA471")
        static let warning = UIColor(hex: "E37318")
        static let error = UIColor(hex: "D54941")
        static let neutral = UIColor(hex: "86909C")
    }
    enum ZIndex {
        static let mask = Int(100)
        static let modal = Int(200)
        static let toast = Int(300)
        static let alert = Int(400)
    }
}
