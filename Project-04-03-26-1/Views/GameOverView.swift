//
//  GameOverView.swift
//  Project-04-03-26-1

import SwiftUI

struct GameOverView: View {
    @ObservedObject var gameViewModel: GameViewModel
    @ObservedObject var mainViewModel: MainViewModel
    @ObservedObject private var gameData = GameData.shared

    private var isNewRecord: Bool {
        gameViewModel.score > 0 && gameViewModel.score >= gameData.highScore
    }

    var body: some View {
        ZStack {
            CosmicBackground()

            VStack(spacing: AppTheme.Spacing.xl) {
                Spacer().frame(height: AppTheme.Spacing.lg)

                // Title
                VStack(spacing: AppTheme.Spacing.xs) {
                    Text("GAME OVER")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .tracking(3)
                        .foregroundStyle(LinearGradient(
                            colors: [.white, .white.opacity(0.80)],
                            startPoint: .leading, endPoint: .trailing
                        ))

                    if isNewRecord {
                        newRecordBadge
                    }
                }

                // Score card
                scoreCard
                    .padding(.horizontal, AppTheme.Spacing.lg)

                // Actions
                VStack(spacing: AppTheme.Spacing.md) {
                    PrimaryButton("Play Again", icon: "arrow.clockwise") {
                        mainViewModel.restartGame()
                    }
                    SecondaryButton("Choose Mode", icon: "list.bullet") {
                        mainViewModel.popPlayToRoot()
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)

                Spacer()
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                backButton { mainViewModel.popPlayToRoot() }
            }
        }
    }

    // MARK: - New Record Badge

    private var newRecordBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: "crown.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(AppTheme.Colors.accentGold)
            Text("NEW RECORD!")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .tracking(2)
                .foregroundColor(AppTheme.Colors.accentGold)
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(AppTheme.Colors.accentGold.opacity(0.18))
                .overlay(Capsule().stroke(AppTheme.Colors.accentGold.opacity(0.55), lineWidth: 1))
        )
        .shadow(color: AppTheme.Colors.accentGold.opacity(0.30), radius: 10, x: 0, y: 3)
    }

    // MARK: - Score Card

    private var scoreCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                )
            RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.45), Color.white.opacity(0.10)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )

            VStack(spacing: 0) {
                // Main score
                VStack(spacing: 6) {
                    Text("Score")
                        .font(AppTheme.Typography.caption())
                        .tracking(1.5)
                        .foregroundColor(.white.opacity(0.55))
                    Text("\(gameViewModel.score)")
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(
                            colors: [.white, .white.opacity(0.85)],
                            startPoint: .top, endPoint: .bottom
                        ))
                        .shadow(color: .black.opacity(0.20), radius: 6, y: 3)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.lg)

                Divider()
                    .background(Color.white.opacity(0.15))
                    .padding(.horizontal, AppTheme.Spacing.lg)

                // Best & Mode row
                HStack(spacing: 0) {
                    scoreInfoCell(
                        label: "Best",
                        value: "\(gameData.highScore)",
                        icon: "trophy.fill",
                        color: AppTheme.Colors.accentGold
                    )
                    Divider()
                        .frame(height: 44)
                        .background(Color.white.opacity(0.15))
                    scoreInfoCell(
                        label: "Mode",
                        value: mainViewModel.currentGameMode.title,
                        icon: mainViewModel.currentGameMode.icon,
                        color: AppTheme.Colors.accentCyan
                    )
                }
                .padding(.vertical, AppTheme.Spacing.md)
            }
        }
        .shadow(color: .black.opacity(0.22), radius: 24, x: 0, y: 10)
        .shadow(color: .black.opacity(0.07), radius: 2, x: 0, y: 1)
    }

    private func scoreInfoCell(label: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(color)
            Text(value)
                .font(AppTheme.Typography.title2())
                .foregroundColor(AppTheme.Colors.textPrimary)
            Text(label)
                .font(AppTheme.Typography.caption())
                .foregroundColor(AppTheme.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}
