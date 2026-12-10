import SwiftUI
import UIKit

/// Dual-personality typography pairing DM Sans for UI clarity with Silkscreen
/// for 8-bit pixel numerals, scaling dynamically via relativeTo text styles.
enum ThemeTypography {
    private static func resolvedFont(
        candidates: [String],
        size: CGFloat,
        relativeTo textStyle: Font.TextStyle,
        fallbackWeight: Font.Weight,
        fallbackDesign: Font.Design
    ) -> Font {
        for name in candidates {
            if UIFont(name: name, size: size) != nil {
                return .custom(name, size: size, relativeTo: textStyle)
            }
        }
        return .system(size: size, weight: fallbackWeight, design: fallbackDesign)
    }

    // MARK: - DM Sans UI Styles
    static let headlineLgMobile = resolvedFont(
        candidates: ["DMSans-Bold", "DM Sans Bold"],
        size: 26,
        relativeTo: .title2,
        fallbackWeight: .bold,
        fallbackDesign: .default
    )

    static let headlineMd = resolvedFont(
        candidates: ["DMSans-Bold", "DM Sans Bold"],
        size: 22,
        relativeTo: .title3,
        fallbackWeight: .bold,
        fallbackDesign: .default
    )

    static let titleMd = resolvedFont(
        candidates: ["DMSans-SemiBold", "DM Sans SemiBold"],
        size: 17,
        relativeTo: .headline,
        fallbackWeight: .semibold,
        fallbackDesign: .default
    )

    static let bodyMd = resolvedFont(
        candidates: ["DMSans-Regular", "DM Sans Regular"],
        size: 15,
        relativeTo: .subheadline,
        fallbackWeight: .regular,
        fallbackDesign: .default
    )

    static let labelLg = resolvedFont(
        candidates: ["DMSans-SemiBold", "DM Sans SemiBold"],
        size: 14,
        relativeTo: .callout,
        fallbackWeight: .semibold,
        fallbackDesign: .default
    )

    static let labelSm = resolvedFont(
        candidates: ["DMSans-Medium", "DM Sans Medium"],
        size: 12,
        relativeTo: .caption,
        fallbackWeight: .medium,
        fallbackDesign: .default
    )

    // MARK: - Silkscreen Pixel Art Numerals
    static let pixelLg = resolvedFont(
        candidates: ["Silkscreen-Bold", "Silkscreen Bold"],
        size: 22,
        relativeTo: .title2,
        fallbackWeight: .bold,
        fallbackDesign: .monospaced
    )

    static let pixelMd = resolvedFont(
        candidates: ["Silkscreen-Bold", "Silkscreen Bold"],
        size: 16,
        relativeTo: .headline,
        fallbackWeight: .bold,
        fallbackDesign: .monospaced
    )

    static let pixelSm = resolvedFont(
        candidates: ["Silkscreen-Regular", "Silkscreen Regular"],
        size: 12,
        relativeTo: .caption,
        fallbackWeight: .regular,
        fallbackDesign: .monospaced
    )
}
