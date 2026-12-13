import SwiftUI
import UIKit

enum AorColor {
    // Primary Brand Accent
    static let coralAccent = Color(hex: 0xFF685B)
    static let coralAccentDark = Color(hex: 0xE65043)
    static let coralSoft = Color(hex: 0xFFECEA)

    // Surfaces & Canvas
    static let canvasBackground = Color(hex: 0xFAFAFC)
    static let cardSurface = Color(hex: 0xFFFFFF)
    static let subtleSurface = Color(hex: 0xF2F2F7)
    static let borderSubtle = Color(hex: 0xE5E5EC)
    static let borderCard = Color(hex: 0xC5C5D2)

    // Typography Colors
    static let textPrimary = Color(hex: 0x1C1C1E)
    static let textSecondary = Color(hex: 0x636366)
    static let textTertiary = Color(hex: 0x8E8E93)

    // Pastel Category & Board Tints
    static let lavenderTint = Color(hex: 0xE6D4FF)
    static let lavenderInk = Color(hex: 0x472782)

    static let mintTint = Color(hex: 0xC8F2DC)
    static let mintInk = Color(hex: 0x115938)

    static let skyTint = Color(hex: 0xCFE8FF)
    static let skyInk = Color(hex: 0x134873)

    static let peachTint = Color(hex: 0xFFD6BA)
    static let peachInk = Color(hex: 0x7A3812)

    // Semantic Accents
    static let successGreen = Color(hex: 0x1D8A56)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

enum AorFont {
    static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    static func thaiTitle(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func thaiBody(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func numeric(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded).monospacedDigit()
    }
}

enum Haptic {
    static func light() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    static func medium() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

struct AorCardModifier: ViewModifier {
    var radius: CGFloat = 16
    var borderColor: Color = AorColor.borderSubtle
    var lineWidth: CGFloat = 1
    var fillColor: Color = AorColor.cardSurface

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(fillColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: lineWidth)
            )
            .shadow(color: Color(hex: 0x1C1C1E, alpha: 0.04), radius: 3, x: 0, y: 1)
    }
}

extension View {
    func aorCard(
        radius: CGFloat = 16,
        borderColor: Color = AorColor.borderSubtle,
        lineWidth: CGFloat = 1,
        fillColor: Color = AorColor.cardSurface
    ) -> some View {
        modifier(AorCardModifier(radius: radius, borderColor: borderColor, lineWidth: lineWidth, fillColor: fillColor))
    }

    /// Roomy line spacing for Thai diacritics so upper/lower tone marks never clip.
    func thaiLineSpacing(_ amount: CGFloat = 5) -> some View {
        self.lineSpacing(amount)
    }
}
