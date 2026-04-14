//
//  ProfileView.swift
//  Project-04-03-26-1

import SwiftUI

struct ProfileView: View {
    @ObservedObject var viewModel: MainViewModel
    @ObservedObject private var gameData = GameData.shared

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.Spacing.xl) {
                profileHero
                menuSection
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .background(CosmicBackground())
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    // MARK: - Hero

    private var profileHero: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous)
                        .fill(Color.white.opacity(0.05))
                )
            RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.45), Color.white.opacity(0.08)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )

            HStack(spacing: AppTheme.Spacing.lg) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [
                                AppTheme.Colors.accentBlueLight,
                                AppTheme.Colors.accentBlue,
                                AppTheme.Colors.accentBlueDark
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 72, height: 72)
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.55), Color.white.opacity(0.15)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                        .frame(width: 72, height: 72)
                    Text("TR")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }
                .shadow(color: AppTheme.Colors.accentBlue.opacity(0.50), radius: 14, x: 0, y: 5)

                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    Text("Player")
                        .font(AppTheme.Typography.title2())
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    CoinDisplay(amount: gameData.totalCoins, size: .medium)
                    if gameData.dailyStreak > 0 {
                        HStack(spacing: 5) {
                            Image(systemName: "flame.fill")
                                .font(.system(size: 12))
                                .foregroundColor(Color(red: 1.0, green: 0.52, blue: 0.22))
                            Text("Streak: \(gameData.dailyStreak) days")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.75))
                        }
                    }
                }
                Spacer()
            }
            .padding(AppTheme.Spacing.lg)
        }
        .padding(.top, AppTheme.Spacing.md)
        .shadow(color: .black.opacity(0.20), radius: 18, x: 0, y: 8)
        .shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1)
    }

    // MARK: - Menu

    private var menuSection: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            ProfileMenuRow(
                title: "Shop",
                icon: "bag.fill",
                subtitle: "Boosters & cosmetics",
                color: AppTheme.Colors.accentGold
            ) { viewModel.navigate(to: .shop, tab: .profile) }

            ProfileMenuRow(
                title: "Statistics",
                icon: "chart.bar.fill",
                subtitle: "Detailed analytics",
                color: AppTheme.Colors.accentCyan
            ) { viewModel.navigate(to: .statistics, tab: .profile) }

            ProfileMenuRow(
                title: "Achievements",
                icon: "trophy.fill",
                subtitle: "\(gameData.unlockedAchievements.count) of \(gameData.achievements.count)",
                color: Color(red: 0.65, green: 0.48, blue: 1.0)
            ) { viewModel.navigate(to: .achievements, tab: .profile) }

            ProfileMenuRow(
                title: "Settings",
                icon: "gearshape.fill",
                subtitle: "Sound & haptics",
                color: .white.opacity(0.70)
            ) { viewModel.navigate(to: .settings, tab: .profile) }
        }
    }
}

// MARK: - ProfileMenuRow

private struct ProfileMenuRow: View {
    let title: String
    let icon: String
    let subtitle: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(color.opacity(0.18))
                        .frame(width: 42, height: 42)
                    Image(systemName: icon)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(color)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(AppTheme.Typography.callout())
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    Text(subtitle)
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.textTertiary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.35))
            }
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                            .fill(Color.white.opacity(0.04))
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                    .stroke(Color.white.opacity(0.16), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}
