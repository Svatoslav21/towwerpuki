//
//  AppTheme.swift
//  Project-04-03-26-1

import SwiftUI

enum AppTheme {

    // MARK: - Colors
    enum Colors {
        // Background — sky blue family
        static let backgroundDark  = Color(red: 0.318, green: 0.663, blue: 0.769) // #51a9c4
        static let backgroundMid   = Color(red: 0.20,  green: 0.50,  blue: 0.64)
        static let backgroundLight = Color(red: 0.50,  green: 0.78,  blue: 0.88)

        // Glass card fills (ultraThinMaterial overlay tint)
        static let backgroundCard         = Color.white.opacity(0.12)
        static let backgroundCardElevated = Color.white.opacity(0.18)
        static let backgroundCardHover    = Color.white.opacity(0.15)

        // Primary action — deep navy (max contrast on sky blue)
        static let accentBlue      = Color(red: 0.07, green: 0.14, blue: 0.36)
        static let accentBlueLight = Color(red: 0.14, green: 0.26, blue: 0.56)
        static let accentBlueDark  = Color(red: 0.04, green: 0.08, blue: 0.22)

        // Secondary — vibrant aqua
        static let accentCyan = Color(red: 0.10, green: 0.84, blue: 0.97)

        // Economy — warm gold
        static let accentGold     = Color(red: 0.97, green: 0.80, blue: 0.28)
        static let accentGoldDark = Color(red: 0.84, green: 0.64, blue: 0.12)

        // Text hierarchy
        static let textPrimary   = Color.white
        static let textSecondary = Color.white.opacity(0.80)
        static let textTertiary  = Color.white.opacity(0.50)

        // Borders
        static let borderSubtle = Color.white.opacity(0.20)
        static let borderAccent = Color.white.opacity(0.46)

        // Semantic
        static let success = Color(red: 0.22, green: 0.86, blue: 0.50)
        static let danger  = Color(red: 0.97, green: 0.34, blue: 0.34)

        // Shadows
        static let shadowSoft = Color.black.opacity(0.18)
        static let glowBlue   = Color(red: 0.07, green: 0.14, blue: 0.36)
    }

    // MARK: - Spacing
    enum Spacing {
        static let xs:  CGFloat = 4
        static let sm:  CGFloat = 8
        static let md:  CGFloat = 16
        static let lg:  CGFloat = 24
        static let xl:  CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Radius  (continuous squircle corners)
    enum Radius {
        static let sm:   CGFloat = 12
        static let md:   CGFloat = 16
        static let lg:   CGFloat = 22
        static let xl:   CGFloat = 28
        static let full: CGFloat = 999
    }

    // MARK: - Typography
    enum Typography {
        static func largeTitle() -> Font { .system(size: 44, weight: .black,    design: .rounded) }
        static func title()      -> Font { .system(size: 32, weight: .bold,     design: .rounded) }
        static func title2()     -> Font { .system(size: 24, weight: .semibold, design: .rounded) }
        static func headline()   -> Font { .system(size: 17, weight: .semibold, design: .rounded) }
        static func body()       -> Font { .system(size: 16, weight: .regular,  design: .rounded) }
        static func callout()    -> Font { .system(size: 15, weight: .medium,   design: .rounded) }
        static func caption()    -> Font { .system(size: 13, weight: .medium,   design: .rounded) }
    }

    // MARK: - Animation
    enum Animation {
        static let quick    = SwiftUI.Animation.easeOut(duration: 0.18)
        static let standard = SwiftUI.Animation.easeInOut(duration: 0.28)
        static let spring   = SwiftUI.Animation.spring(response: 0.38, dampingFraction: 0.72)
        static let bouncy   = SwiftUI.Animation.spring(response: 0.46, dampingFraction: 0.62)
    }
}
