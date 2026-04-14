//
//  LeaderboardView.swift
//  Project-04-03-26-1

import SwiftUI

struct LeaderboardView: View {
    @ObservedObject var viewModel: MainViewModel
    @ObservedObject private var gameData = GameData.shared

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.Spacing.xl) {
                // Page title (inline with background)
                pageHeader

                bestScoreHero
                achievementsPreview

                Button {
                    viewModel.navigate(to: .achievements, tab: .leaderboard)
                } label: {
                    SecondaryButton("All Achievements", icon: "trophy.fill") {}
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .background(CosmicBackground())
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    private var pageHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Records")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient(
                        colors: [.white, .white.opacity(0.88)],
                        startPoint: .leading, endPoint: .trailing
                    ))
                Text("Your personal bests")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .tracking(0.8)
                    .foregroundColor(.white.opacity(0.52))
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(AppTheme.Colors.accentGold.opacity(0.18))
                    .frame(width: 48, height: 48)
                Image(systemName: "trophy.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.accentGold)
            }
            .shadow(color: AppTheme.Colors.accentGold.opacity(0.25), radius: 8)
        }
        .padding(.top, AppTheme.Spacing.md)
        .padding(.horizontal, AppTheme.Spacing.sm)
    }

    // MARK: - Best score hero card

    private var bestScoreHero: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    AppTheme.Colors.accentGold.opacity(0.12),
                                    Color.clear
                                ],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                )
            RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            AppTheme.Colors.accentGold.opacity(0.45),
                            Color.white.opacity(0.10)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )

            VStack(spacing: AppTheme.Spacing.lg) {
                VStack(spacing: 6) {
                    Text("YOUR BEST SCORE")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .tracking(2.5)
                        .foregroundColor(.white.opacity(0.52))
                    Text("\(gameData.highScore)")
                        .font(.system(size: 72, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(
                            colors: [.white, .white.opacity(0.85)],
                            startPoint: .top, endPoint: .bottom
                        ))
                        .shadow(color: .black.opacity(0.20), radius: 8, y: 4)
                }

                HStack(spacing: AppTheme.Spacing.lg) {
                    achievementPill(
                        value: "\(gameData.unlockedAchievements.count)/\(gameData.achievements.count)",
                        icon: "star.fill",
                        color: AppTheme.Colors.accentGold
                    )
                    achievementPill(
                        value: "\(gameData.gamesPlayed)",
                        icon: "gamecontroller.fill",
                        color: AppTheme.Colors.accentCyan
                    )
                    achievementPill(
                        value: "\(gameData.dailyStreak)d",
                        icon: "flame.fill",
                        color: Color(red: 1.0, green: 0.52, blue: 0.22)
                    )
                }
            }
            .padding(AppTheme.Spacing.xl)
        }
        .shadow(color: AppTheme.Colors.accentGold.opacity(0.18), radius: 20, x: 0, y: 8)
        .shadow(color: .black.opacity(0.14), radius: 4, x: 0, y: 2)
    }

    private func achievementPill(value: String, icon: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(
            Capsule()
                .fill(color.opacity(0.15))
                .overlay(Capsule().stroke(color.opacity(0.35), lineWidth: 1))
        )
    }

    // MARK: - Achievements preview

    private var achievementsPreview: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack {
                Text("Recent Achievements")
                    .font(AppTheme.Typography.headline())
                    .foregroundColor(.white.opacity(0.80))
                Spacer()
            }

            ForEach(gameData.achievements.prefix(3)) { a in
                AchievementPreviewRow(
                    achievement: a,
                    unlocked: gameData.isAchievementUnlocked(a.id),
                    progress: gameData.progressForAchievement(a)
                )
            }
        }
    }
}

// MARK: - AchievementPreviewRow

private struct AchievementPreviewRow: View {
    let achievement: Achievement
    let unlocked: Bool
    let progress: Int

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(unlocked
                          ? AppTheme.Colors.accentGold.opacity(0.20)
                          : Color.white.opacity(0.10))
                    .frame(width: 44, height: 44)
                Image(systemName: achievement.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(unlocked ? AppTheme.Colors.accentGold : AppTheme.Colors.textTertiary)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(achievement.title)
                    .font(AppTheme.Typography.callout())
                    .foregroundColor(AppTheme.Colors.textPrimary)
                Text(achievement.description)
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.textTertiary)
                ProgressView(value: Double(min(progress, achievement.target)), total: Double(achievement.target))
                    .tint(unlocked ? AppTheme.Colors.success : AppTheme.Colors.accentCyan)
                    .frame(height: 3)
            }

            Spacer()

            if unlocked {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(AppTheme.Colors.success)
            } else {
                VStack(spacing: 2) {
                    CoinView(size: 14)
                    Text("+\(achievement.reward)")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.Colors.accentGold)
                }
            }
        }
        .padding(AppTheme.Spacing.md)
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
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 3)
    }
}
