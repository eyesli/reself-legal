//
//  Color+Extensions.swift
//  ReSelf
//
//  Color 扩展
//

import SwiftUI

extension Color {
    /// 从十六进制字符串创建颜色
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    /// 转换为十六进制字符串
    func toHex() -> String? {
        let uic = UIColor(self)
        guard let components = uic.cgColor.components, components.count >= 3 else {
            return nil
        }
        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        var a = Float(1.0)
        
        if components.count >= 4 {
            a = Float(components[3])
        }
        
        if a != Float(1.0) {
            return String(format: "%02lX%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255), lroundf(a * 255))
        } else {
            return String(format: "%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255))
        }
    }

    /// 根据系统明暗模式返回不同颜色
    static func adaptive(light: String, dark: String) -> Color {
        Color(
            uiColor: UIColor { traitCollection in
                let hex = traitCollection.userInterfaceStyle == .dark ? dark : light
                return UIColor(hex: hex)
            }
        )
    }
}

// MARK: - App Theme Colors

extension Color {
    // 主色调
    static let primaryCyan = Color.adaptive(light: "56AB91", dark: "6FC1A8")
    static let primaryGreen = Color.adaptive(light: "358F80", dark: "4FA698")
    static let primaryAmber = Color.adaptive(light: "D4A373", dark: "E0B98E")
    
    // 背景色
    static let backgroundDark = Color.adaptive(light: "FAFAF9", dark: "0F1716")
    static let backgroundCard = Color.adaptive(light: "FFFFFF", dark: "1A2625")
    static let backgroundSecondary = Color.adaptive(light: "F2F4F3", dark: "233330")
    
    // 文字色
    static let textPrimary = Color.adaptive(light: "2A332E", dark: "E8ECEB")
    static let textSecondary = Color.adaptive(light: "6B7A75", dark: "9CA8A5")
    static let textMuted = Color.adaptive(light: "8A9894", dark: "7F8C88")
    
    // 强对比色（用于亮色按钮上的文字等）
    static let inkDark = Color(hex: "0B0E1A")
    
    // 状态色
    static let success = Color.adaptive(light: "56AB91", dark: "6FC1A8")
    static let warning = Color.adaptive(light: "D4A373", dark: "E0B98E")
    static let error = Color.adaptive(light: "D1433F", dark: "E55A50")
    static let info = Color.adaptive(light: "4C6FFF", dark: "7B8DFF")
    
    // 渐变色
    static let gradientStart = Color.adaptive(light: "56AB91", dark: "6FC1A8")
    static let gradientEnd = Color.adaptive(light: "358F80", dark: "4FA698")
    
    // 成就颜色
    static let bronze = Color(hex: "CD7F32")
    static let silver = Color(hex: "C0C0C0")
    static let gold = Color(hex: "FFD700")
    static let platinum = Color(hex: "E5E4E2")
}

// MARK: - Gradient Extensions

extension LinearGradient {
    static let primaryGradient = LinearGradient(
        colors: [Color.primaryCyan, Color.primaryGreen],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let warmGradient = LinearGradient(
        colors: [Color.primaryAmber, Color(hex: "FDCB6E")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let etherealGradient = LinearGradient(
        colors: [Color.primaryCyan, Color.primaryGreen],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let goldGradient = LinearGradient(
        colors: [Color.primaryAmber, Color.adaptive(light: "BC8A5F", dark: "C99667")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let darkGradient = LinearGradient(
        colors: [Color.backgroundDark, Color.backgroundCard],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let cardGradient = LinearGradient(
        colors: [Color.backgroundCard.opacity(0.8), Color.backgroundSecondary.opacity(0.6)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - UIColor Helpers

private extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}
