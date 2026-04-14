//
//  AchievementsView.swift
//  Project-04-03-26-1

import SwiftUI

struct AchievementsView: View {
    @ObservedObject private var gameData = GameData.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.Spacing.lg) {
                // Summary pill
                HStack(spacing: AppTheme.Spacing.md) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(AppTheme.Colors.accentGold.opacity(0.18))
                            .frame(width: 44, height: 44)
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(AppTheme.Colors.accentGold)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(gameData.unlockedAchievements.count) / \(gameData.achievements.count)")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundColor(AppTheme.Colors.accentGold)
                        Text("achievements unlocked")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(.white.opacity(0.55))
                    }
                    Spacer()
                }
                .padding(AppTheme.Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                                .fill(AppTheme.Colors.accentGold.opacity(0.05))
                        )
                )
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                        .stroke(AppTheme.Colors.accentGold.opacity(0.30), lineWidth: 1)
                )

                ForEach(gameData.achievements) { a in
                    AchievementDetailRow(
                        achievement: a,
                        unlocked: gameData.isAchievementUnlocked(a.id),
                        progress: gameData.progressForAchievement(a)
                    )
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .background(CosmicBackground())
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { backButton { dismiss() } }
            ToolbarItem(placement: .principal) { navTitle("Achievements") }
        }
    }
}

// MARK: - AchievementDetailRow

private struct AchievementDetailRow: View {
    let achievement: Achievement
    let unlocked: Bool
    let progress: Int

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                        .fill(unlocked ? AppTheme.Colors.accentGold.opacity(0.05) : Color.white.opacity(0.03))
                )
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .stroke(
                    unlocked
                    ? LinearGradient(
                        colors: [AppTheme.Colors.accentGold.opacity(0.50), AppTheme.Colors.accentGold.opacity(0.10)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    : LinearGradient(
                        colors: [Color.white.opacity(0.22), Color.white.opacity(0.06)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )

            HStack(spacing: AppTheme.Spacing.md) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(unlocked
                              ? AppTheme.Colors.accentGold.opacity(0.22)
                              : Color.white.opacity(0.10))
                        .frame(width: 50, height: 50)
                    Image(systemName: achievement.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(unlocked ? AppTheme.Colors.accentGold : AppTheme.Colors.textTertiary)
                }
                .shadow(color: unlocked ? AppTheme.Colors.accentGold.opacity(0.30) : .clear, radius: 8)

                VStack(alignment: .leading, spacing: 5) {
                    Text(achievement.title)
                        .font(AppTheme.Typography.headline())
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    Text(achievement.description)
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.textTertiary)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.12))
                                .frame(height: 5)
                            Capsule()
                                .fill(unlocked ? AppTheme.Colors.success : AppTheme.Colors.accentCyan)
                                .frame(
                                    width: geo.size.width * min(CGFloat(progress) / CGFloat(achievement.target), 1.0),
                                    height: 5
                                )
                        }
                    }
                    .frame(height: 5)
                }

                Spacer()

                // Status
                if unlocked {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 24))
                        .foregroundColor(AppTheme.Colors.success)
                        .shadow(color: AppTheme.Colors.success.opacity(0.35), radius: 8)
                } else {
                    VStack(spacing: 3) {
                        CoinView(size: 16)
                        Text("+\(achievement.reward)")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.Colors.accentGold)
                    }
                }
            }
            .padding(AppTheme.Spacing.md)
        }
        .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 4)
        .shadow(color: .black.opacity(0.05), radius: 1, x: 0, y: 1)
    }
}
