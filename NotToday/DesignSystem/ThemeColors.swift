import SwiftUI
import UIKit

/// Adaptive Light & Dark semantic color tokens matching `nottoday_design_system.md`
/// and the NotToday Figma design system.
enum ThemeColors {
    // MARK: - Brand & Fixed Accents
    static let indigoPrimary = Color(hex: 0x5E60CE)
    static let teal = Color(hex: 0x218380)
    static let skyCyan = Color(hex: 0x73D2DE)
    static let marigold = Color(hex: 0xFFBC42)
    static let progressGreen = Color(hex: 0x22C55E)
    static let coinGold = Color(hex: 0xFFBC42)
    static let coinGoldShade = Color(hex: 0x9E6E00)
    static let sparkleYellow = Color(hex: 0xFACC15)

    // MARK: - Pixel Piggy Bank Palette
    static let piggyBody = Color(hex: 0xF472B6)
    static let piggyHighlight = Color(hex: 0xF9A8D4)
    static let piggySnout = Color(hex: 0xFCE7F3)
    static let piggySlot = Color(hex: 0x831843)
    static let piggyEye = Color(hex: 0x191C1E)

    // MARK: - Adaptive Light / Dark Semantic Tokens
    static let primary = adaptive(light: 0x4546B4, dark: 0xC1C1FF)
    static let onPrimary = adaptive(light: 0xFFFFFF, dark: 0x1D1A8F)
    static let primaryContainer = Color(hex: 0x5E60CE)
    static let onPrimaryContainer = Color(hex: 0xF1EEFF)

    static let secondary = adaptive(light: 0x006A67, dark: 0x7DD5D1)
    static let onSecondary = adaptive(light: 0xFFFFFF, dark: 0x003735)
    static let secondaryContainer = adaptive(light: 0x9AF2EE, dark: 0x007572)
    static let onSecondaryContainer = adaptive(light: 0x00706E, dark: 0x9FF7F3)

    static let error = adaptive(light: 0xBA1A1A, dark: 0xFFB4AB)
    static let errorContainer = adaptive(light: 0xFFDAD6, dark: 0x93000A)
    static let onErrorContainer = adaptive(light: 0x93000A, dark: 0xFFDAD6)

    static let appBackground = adaptive(light: 0xFCF8FF, dark: 0x131319)
    static let cardSurface = adaptive(light: 0xFFFFFF, dark: 0x1F1F26)
    static let surfaceContainerLow = adaptive(light: 0xF5F2FC, dark: 0x1B1B22)
    static let surfaceContainer = adaptive(light: 0xF0ECF6, dark: 0x1F1F26)
    static let surfaceContainerHigh = adaptive(light: 0xEAE7F1, dark: 0x2A2931)
    static let surfaceContainerHighest = adaptive(light: 0xE4E1EB, dark: 0x35343B)

    static let onSurface = adaptive(light: 0x1B1B22, dark: 0xE4E1EB)
    static let onSurfaceVariant = adaptive(light: 0x464553, dark: 0xC7C5D5)
    static let outline = adaptive(light: 0x777684, dark: 0x918F9E)
    static let outlineVariant = adaptive(light: 0xC7C5D5, dark: 0x464553)

    static let progressTrack = adaptive(light: 0xE2E8F0, dark: 0x35343B)
    static let speedDialButtonBg = adaptive(light: 0xEAE7F1, dark: 0x2A2931)
    static let addButtonTintBg = adaptive(light: 0xE6E4FA, dark: 0x2F2E4D)
    static let calendarDepositTint = adaptive(light: 0xECFDF5, dark: 0x132E24)
    static let calendarSelectedTint = adaptive(light: 0xECEBFF, dark: 0x292852)
    static let conversionBannerBg = adaptive(light: 0xE0FAF8, dark: 0x123231)

    // MARK: - Helpers
    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1.0) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }
}
