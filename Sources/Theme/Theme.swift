// Design tokens for BundleWish — Preset B (温暖米黄 Warm Beige).
// References:
//   /Users/jacob/.mavis/skills/ios-app-design-system/SKILL.md (Preset B)
//   /Volumes/macSSD/aimobile/bundlewish/product-strategy.md (UI 设计规格)
//
// Three rules from personality brief:
//   1) The user is an adult — calm, no nags, no upsells
//   2) Planning mode, not buying mode — Decision Card is the moral north star
//   3) A wishlist is a journal, not a checklist — date stamp + 1-line memo
//
// Anti-AI-taste rules (6 mandatory):
//   - 暖米黄 + 单一暖橙 accent, NOT 紫蓝渐变
//   - 12/16/6 三个半径 (button/card/tag), NOT 8px 统一
//   - 单栏长卡, NOT 4 等分卡片网格
//   - 左对齐 + 数据驱动右侧, NOT 居中对称
//   - 17pt body + 22pt 标题, NOT 滥用大字号
//   - 全 SF Symbols, NOT emoji

import SwiftUI

enum Theme {
    // Backgrounds — warm cream paper, dark mode uses warm grey (not pure black)
    static let paperLight = Color(red: 0.980, green: 0.969, blue: 0.949)  // #FAF7F2
    static let paperDark  = Color(red: 0.122, green: 0.118, blue: 0.106)  // #1F1E1B

    // Text — warm brown ink on paper, soft cream on dark
    static let inkLight = Color(red: 0.235, green: 0.227, blue: 0.212)   // #3C3A36
    static let inkDark  = Color(red: 0.910, green: 0.898, blue: 0.871)   // #E8E5DE

    // Secondary text — slightly faded
    static let inkSoftLight = Color(red: 0.545, green: 0.525, blue: 0.502) // #8B8680
    static let inkSoftDark  = Color(red: 0.624, green: 0.604, blue: 0.572) // #9F9A92

    // Accent — Apple system orange (used ONLY for alerts/CTA)
    static let accent         = Color(red: 1.000, green: 0.584, blue: 0.000)  // #FF9500
    static let accentSoft     = Color(red: 0.988, green: 0.894, blue: 0.765)  // #FCE4C3

    // Semantic colors
    static let success        = Color(red: 0.204, green: 0.780, blue: 0.349)  // #34C759
    static let danger         = Color(red: 1.000, green: 0.231, blue: 0.188)  // #FF3B30

    // Dividers — soft, warm
    static let dividerLight   = Color(red: 0.910, green: 0.886, blue: 0.847, opacity: 0.6)
    static let dividerDark    = Color(red: 0.173, green: 0.165, blue: 0.149, opacity: 0.6)

    // Radius — non-uniform per design system rule
    static let radiusButton: CGFloat    = 12
    static let radiusCard: CGFloat      = 16
    static let radiusTag: CGFloat       = 6
    static let radiusWidget: CGFloat    = 14
    static let radiusSheetHandle: CGFloat = 4

    // Spacing scale
    static let spaceXS: CGFloat  = 4
    static let spaceS: CGFloat   = 8
    static let spaceM: CGFloat   = 12
    static let spaceL: CGFloat   = 16
    static let spaceXL: CGFloat  = 24
    static let spaceXXL: CGFloat = 32

    // Typography
    static let bodyText      = Font.system(size: 17, weight: .regular, design: .default)
    static let caption       = Font.system(size: 13, weight: .regular, design: .default)
    static let tabLabel      = Font.system(size: 11, weight: .medium, design: .default)
    static let sectionTitle  = Font.system(size: 22, weight: .semibold, design: .serif)
    static let priceHero     = Font.system(size: 28, weight: .bold, design: .rounded)
    static let verdictDisplay = Font.system(size: 48, weight: .heavy, design: .rounded)

    // Motion — Preset B "page turn" feel (slightly slower than Preset A)
    static let pressMotion: Animation = .spring(response: 0.25, dampingFraction: 0.7)
    static let pageMotion: Animation  = .spring(response: 0.35, dampingFraction: 0.85)
    static let popupMotion: Animation = .spring(response: 0.40, dampingFraction: 0.75)
    static let ribbonRollover: Animation = .easeInOut(duration: 0.6)

    // Resolved palette for current color scheme
    static func background(for scheme: ColorScheme) -> Color {
        scheme == .dark ? paperDark : paperLight
    }
    static func ink(for scheme: ColorScheme) -> Color {
        scheme == .dark ? inkDark : inkLight
    }
    static func inkSoft(for scheme: ColorScheme) -> Color {
        scheme == .dark ? inkSoftDark : inkSoftLight
    }
    static func divider(for scheme: ColorScheme) -> Color {
        scheme == .dark ? dividerDark : dividerLight
    }
}

enum Haptics {
    static func light() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func medium() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func heavy() { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func warning() { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
    static func selection() { UISelectionFeedbackGenerator().selectionChanged() }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}
