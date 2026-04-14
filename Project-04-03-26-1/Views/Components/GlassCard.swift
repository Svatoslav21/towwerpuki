//
//  GlassCard.swift
//  Project-04-03-26-1

import SwiftUI

// MARK: - GlassCard

struct GlassCard<Content: View>: View {
    let content: Content
    var elevated: Bool = false

    init(elevated: Bool = false, @ViewBuilder content: () -> Content) {
        self.elevated = elevated
        self.content  = content()
    }

    var body: some View {
        content
            .padding(AppTheme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(glassBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
            .overlay(glassBorder)
            .shadow(color: .black.opacity(elevated ? 0.24 : 0.13),
                    radius: elevated ? 22 : 10, x: 0, y: elevated ? 9 : 4)
            .shadow(color: .black.opacity(0.06), radius: 1, x: 0, y: 1)
    }

    private var glassBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .fill(.ultraThinMaterial)
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .fill(Color.white.opacity(elevated ? 0.08 : 0.04))
        }
    }

    private var glassBorder: some View {
        RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
            .stroke(
                LinearGradient(
                    colors: [
                        Color.white.opacity(elevated ? 0.55 : 0.38),
                        Color.white.opacity(elevated ? 0.12 : 0.07)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1
            )
    }
}

// MARK: - PrimaryButton

struct PrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title  = title
        self.icon   = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.sm) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .bold))
                }
                Text(title)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .tracking(0.4)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
            )
            .shadow(color: AppTheme.Colors.accentBlue.opacity(0.55), radius: 18, x: 0, y: 7)
            .shadow(color: .black.opacity(0.20), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private var primaryBackground: some View {
        ZStack {
            // Deep navy gradient
            LinearGradient(
                colors: [
                    AppTheme.Colors.accentBlueLight,
                    AppTheme.Colors.accentBlue,
                    AppTheme.Colors.accentBlueDark
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            // Inner top-highlight sheen
            LinearGradient(
                colors: [Color.white.opacity(0.18), Color.clear],
                startPoint: .top,
                endPoint: .init(x: 0.5, y: 0.55)
            )
        }
    }
}

// MARK: - SecondaryButton

struct SecondaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title  = title
        self.icon   = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.sm) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .medium))
                }
                Text(title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
            }
            .foregroundColor(AppTheme.Colors.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                            .fill(Color.white.opacity(0.05))
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                    .stroke(Color.white.opacity(0.30), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - ScaleButtonStyle

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(AppTheme.Animation.quick, value: configuration.isPressed)
    }
}

// MARK: - CoinDisplay

struct CoinDisplay: View {
    let amount: Int
    var size: CoinDisplaySize = .medium

    enum CoinDisplaySize {
        case small, medium, large
        var coinSize: CGFloat {
            switch self {
            case .small:  return 18
            case .medium: return 22
            case .large:  return 26
            }
        }
        var font: Font {
            switch self {
            case .small:  return AppTheme.Typography.caption()
            case .medium: return AppTheme.Typography.callout()
            case .large:  return AppTheme.Typography.headline()
            }
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            CoinView(size: size.coinSize)
            Text("\(amount)")
                .font(size.font)
                .fontWeight(.bold)
                .foregroundColor(AppTheme.Colors.textPrimary)
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, AppTheme.Spacing.sm)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .fill(Color.white.opacity(0.06))
                )
        )
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(
                    LinearGradient(
                        colors: [
                            AppTheme.Colors.accentGold.opacity(0.55),
                            AppTheme.Colors.accentGoldDark.opacity(0.25)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: AppTheme.Colors.accentGold.opacity(0.20), radius: 6, x: 0, y: 2)
    }
}
