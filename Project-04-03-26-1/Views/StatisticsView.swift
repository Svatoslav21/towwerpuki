//
//  StatisticsView.swift
//  Project-04-03-26-1

import SwiftUI

struct StatisticsView: View {
    @ObservedObject private var gameData = GameData.shared
    @Environment(\.dismiss) private var dismiss

    private var rows: [(String, String, String, Color)] {
        [
            ("Best Score",     "\(gameData.highScore)",                                 "trophy.fill",               AppTheme.Colors.accentGold),
            ("Total Games",    "\(gameData.gamesPlayed)",                               "gamecontroller.fill",       AppTheme.Colors.accentCyan),
            ("Blocks Placed",  "\(gameData.totalBlocksPlaced)",                         "square.stack.3d.up.fill",   Color(red: 0.65, green: 0.48, blue: 1.0)),
            ("Coins Earned",   "\(gameData.totalCoinsEarned)",                          "dollarsign.circle.fill",    AppTheme.Colors.accentGold),
            ("Day Streak",     "\(gameData.dailyStreak)",                               "flame.fill",                Color(red: 1.0, green: 0.52, blue: 0.22)),
            ("Achievements",   "\(gameData.unlockedAchievements.count)/\(gameData.achievements.count)", "star.fill", AppTheme.Colors.accentCyan)
        ]
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.Spacing.md) {
                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                    StatRow(title: row.0, value: row.1, icon: row.2, color: row.3)
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .background(CosmicBackground())
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { backButton { dismiss() } }
            ToolbarItem(placement: .principal) { navTitle("Statistics") }
        }
    }
}

// MARK: - StatRow

private struct StatRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                        .fill(Color.white.opacity(0.04))
                )
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.30), Color.white.opacity(0.07)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )

            HStack(spacing: AppTheme.Spacing.lg) {
                ZStack {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(color.opacity(0.18))
                        .frame(width: 48, height: 48)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(color)
                }
                .shadow(color: color.opacity(0.25), radius: 6, x: 0, y: 2)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(AppTheme.Typography.caption())
                        .tracking(0.5)
                        .foregroundColor(AppTheme.Colors.textTertiary)
                    Text(value)
                        .font(AppTheme.Typography.title2())
                        .foregroundColor(AppTheme.Colors.textPrimary)
                }

                Spacer()
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.vertical, AppTheme.Spacing.md)
        }
        .shadow(color: .black.opacity(0.10), radius: 8, x: 0, y: 3)
    }
}
