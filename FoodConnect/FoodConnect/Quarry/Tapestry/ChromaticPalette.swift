//
//  ChromaticPalette.swift
//  FoodConnect
//
//  Color theme and design constants for the game
//

import UIKit

// MARK: - Chromatic Palette (Color Theme)
struct ChromaticPalette {

    // Primary Colors - Warm Nature Theme
    static let verdantMeadow = UIColor(hex: "#4CAF50")       // Green - nature
    static let sunflowerGlow = UIColor(hex: "#FFC107")       // Yellow - warmth
    static let tangerineZest = UIColor(hex: "#FF9800")       // Orange - energy
    static let coralBlossom = UIColor(hex: "#FF6B6B")        // Coral - playful
    static let ceruleanSky = UIColor(hex: "#42A5F5")         // Blue - trust
    static let lavenderMist = UIColor(hex: "#AB47BC")        // Purple - magic

    // Background Colors
    static let parchmentCream = UIColor(hex: "#FFF8E1")      // Light cream background
    static let honeydewFrost = UIColor(hex: "#E8F5E9")       // Light green tint
    static let midnightVelvet = UIColor(hex: "#1A237E")      // Dark blue for contrast
    static let ivoryCanvas = UIColor(hex: "#FFFDE7")         // Off-white

    // Game Element Colors
    static let emeraldVictory = UIColor(hex: "#66BB6A")      // Success green
    static let crimsonDefeat = UIColor(hex: "#EF5350")       // Error red
    static let amberCaution = UIColor(hex: "#FFCA28")        // Warning yellow
    static let sapphireLink = UIColor(hex: "#5C6BC0")        // Connection line

    // Text Colors
    static let obsidianInk = UIColor(hex: "#212121")         // Primary text
    static let slateWhisper = UIColor(hex: "#757575")        // Secondary text
    static let snowWhite = UIColor(hex: "#FFFFFF")           // White text

    // Card & Button Colors
    static let buttercreamCard = UIColor(hex: "#FFFEF5")     // Card background
    static let peachNectar = UIColor(hex: "#FFAB91")         // Button highlight
    static let mintGlacier = UIColor(hex: "#80CBC4")         // Secondary button

    // Gradient Arrays
    static let sunriseGradient: [CGColor] = [
        UIColor(hex: "#FF9A8B").cgColor,
        UIColor(hex: "#FF6A88").cgColor,
        UIColor(hex: "#FF99AC").cgColor
    ]

    static let forestGradient: [CGColor] = [
        UIColor(hex: "#56ab2f").cgColor,
        UIColor(hex: "#a8e063").cgColor
    ]

    static let oceanGradient: [CGColor] = [
        UIColor(hex: "#667eea").cgColor,
        UIColor(hex: "#764ba2").cgColor
    ]

    static let meadowGradient: [CGColor] = [
        UIColor(hex: "#11998e").cgColor,
        UIColor(hex: "#38ef7d").cgColor
    ]

    static let sunsetGradient: [CGColor] = [
        UIColor(hex: "#f093fb").cgColor,
        UIColor(hex: "#f5576c").cgColor
    ]

    static let goldenHourGradient: [CGColor] = [
        UIColor(hex: "#F2994A").cgColor,
        UIColor(hex: "#F2C94C").cgColor
    ]

    static let homeBackgroundGradient: [CGColor] = [
        UIColor(hex: "#E8F5E9").cgColor,
        UIColor(hex: "#FFF8E1").cgColor,
        UIColor(hex: "#FFECB3").cgColor
    ]

    // Connection Line Colors
    static let linkageHues: [UIColor] = [
        UIColor(hex: "#FF6B6B"),
        UIColor(hex: "#4ECDC4"),
        UIColor(hex: "#45B7D1"),
        UIColor(hex: "#96CEB4"),
        UIColor(hex: "#FFEAA7"),
        UIColor(hex: "#DDA0DD"),
        UIColor(hex: "#98D8C8"),
        UIColor(hex: "#F7DC6F")
    ]
}

// MARK: - Dimensional Constants
struct DimensionalMetrics {

    // Corner Radius
    static let petiteRadius: CGFloat = 8
    static let standardRadius: CGFloat = 12
    static let amplifiedRadius: CGFloat = 16
    static let grandeurRadius: CGFloat = 24
    static let circularRadius: CGFloat = 9999

    // Spacing
    static let minuteSpacing: CGFloat = 4
    static let compactSpacing: CGFloat = 8
    static let regularSpacing: CGFloat = 12
    static let commodiousSpacing: CGFloat = 16
    static let expansiveSpacing: CGFloat = 24
    static let generousSpacing: CGFloat = 32

    // Button Heights
    static let diminutiveButton: CGFloat = 36
    static let conventionalButton: CGFloat = 48
    static let prominentButton: CGFloat = 56
    static let monumentalButton: CGFloat = 64

    // Card Dimensions
    static let animalCardMagnitude: CGFloat = 70
    static let foodLabelAltitude: CGFloat = 44

    // Line Width
    static let hairlineStroke: CGFloat = 1
    static let slenderStroke: CGFloat = 2
    static let robustStroke: CGFloat = 3
    static let connectionStroke: CGFloat = 4

    // Shadow
    static let subtleShadowOpacity: Float = 0.1
    static let moderateShadowOpacity: Float = 0.2
    static let pronouncedShadowOpacity: Float = 0.3
    static let shadowOffset = CGSize(width: 0, height: 4)
    static let shadowRadius: CGFloat = 8
}

// MARK: - Typography Constants
struct TypographySpec {

    static func diminutiveFont(weight: UIFont.Weight = .regular) -> UIFont {
        return UIFont.systemFont(ofSize: 12, weight: weight)
    }

    static func compactFont(weight: UIFont.Weight = .regular) -> UIFont {
        return UIFont.systemFont(ofSize: 14, weight: weight)
    }

    static func standardFont(weight: UIFont.Weight = .regular) -> UIFont {
        return UIFont.systemFont(ofSize: 16, weight: weight)
    }

    static func enlargedFont(weight: UIFont.Weight = .regular) -> UIFont {
        return UIFont.systemFont(ofSize: 18, weight: weight)
    }

    static func prominentFont(weight: UIFont.Weight = .semibold) -> UIFont {
        return UIFont.systemFont(ofSize: 20, weight: weight)
    }

    static func grandeurFont(weight: UIFont.Weight = .bold) -> UIFont {
        return UIFont.systemFont(ofSize: 24, weight: weight)
    }

    static func colossalFont(weight: UIFont.Weight = .bold) -> UIFont {
        return UIFont.systemFont(ofSize: 32, weight: weight)
    }

    static func titanicFont(weight: UIFont.Weight = .heavy) -> UIFont {
        return UIFont.systemFont(ofSize: 42, weight: weight)
    }

    // Game-specific fonts
    static let scoreLabelFont = UIFont.monospacedDigitSystemFont(ofSize: 28, weight: .bold)
    static let timerDisplayFont = UIFont.monospacedDigitSystemFont(ofSize: 36, weight: .heavy)
    static let foodWordFont = UIFont.systemFont(ofSize: 15, weight: .semibold)
}

// MARK: - Animation Durations
struct TemporalCadence {
    static let instantaneous: TimeInterval = 0.1
    static let brisk: TimeInterval = 0.2
    static let standard: TimeInterval = 0.3
    static let leisurely: TimeInterval = 0.5
    static let deliberate: TimeInterval = 0.8
    static let gradual: TimeInterval = 1.0
}

// MARK: - UIColor Hex Extension
extension UIColor {
    convenience init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        let red = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgb & 0x0000FF) / 255.0

        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}

// MARK: - Screen Adaptation Helper
struct CanvasDimensions {

    static var screenWidth: CGFloat {
        return UIScreen.main.bounds.width
    }

    static var screenHeight: CGFloat {
        return UIScreen.main.bounds.height
    }

    static var safeAreaInsets: UIEdgeInsets {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return .zero
        }
        return window.safeAreaInsets
    }

    static var isCompactDevice: Bool {
        return screenWidth < 375
    }

    static var isExpandedDevice: Bool {
        return screenWidth >= 414
    }

    static func adaptiveValue(compact: CGFloat, regular: CGFloat, expanded: CGFloat) -> CGFloat {
        if isCompactDevice {
            return compact
        } else if isExpandedDevice {
            return expanded
        }
        return regular
    }

    static func proportionalWidth(_ ratio: CGFloat) -> CGFloat {
        return screenWidth * ratio
    }

    static func proportionalHeight(_ ratio: CGFloat) -> CGFloat {
        return screenHeight * ratio
    }
}
