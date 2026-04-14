//
//  HomeView.swift
//  Project-04-03-26-1

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: MainViewModel
    @ObservedObject private var gameData = GameData.shared

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.Spacing.xl) {
                heroSection
                dailyRewardCard
                actionSection
                statsSection
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .background(CosmicBackground())
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    // MARK: - Hero

    private var heroSection: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text("WELCOME")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient(
                        colors: [.white, .white.opacity(0.88)],
                        startPoint: .leading, endPoint: .trailing
                    ))
                Text("Stack. Rise. Conquer.")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .tracking(2.2)
                    .foregroundColor(.white.opacity(0.55))
                    .padding(.top, 2)
            }
            Spacer()
            CoinDisplay(amount: gameData.totalCoins, size: .large)
                .padding(.top, AppTheme.Spacing.sm)
        }
        .padding(.top, AppTheme.Spacing.md)
        .padding(.horizontal, AppTheme.Spacing.sm)
    }

    // MARK: - Daily Reward

    private var dailyRewardCard: some View {
        let canClaim = gameData.canClaimDailyReward()

        return Button {
            if canClaim { gameData.claimDailyReward() }
        } label: {
            ZStack(alignment: .leading) {
                // Main card
                RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                            .fill(Color.white.opacity(0.07))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        canClaim ? AppTheme.Colors.accentGold.opacity(0.70) : Color.white.opacity(0.30),
                                        Color.white.opacity(0.08)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.2
                            )
                    )

                // Gold left accent strip (only when claimable)
                if canClaim {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(LinearGradient(
                            colors: [AppTheme.Colors.accentGold, AppTheme.Colors.accentGoldDark],
                            startPoint: .top, endPoint: .bottom
                        ))
                        .frame(width: 4)
                        .padding(.vertical, AppTheme.Spacing.sm)
                        .padding(.leading, AppTheme.Spacing.sm)
                }

                // Content
                HStack(spacing: AppTheme.Spacing.md) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [
                                    AppTheme.Colors.accentGold.opacity(0.28),
                                    AppTheme.Colors.accentGoldDark.opacity(0.14)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 52, height: 52)
                        Image(systemName: canClaim ? "gift.fill" : "checkmark.circle.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(canClaim ? AppTheme.Colors.accentGold : AppTheme.Colors.textTertiary)
                    }

                    // Labels
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Daily Reward")
                            .font(AppTheme.Typography.headline())
                            .foregroundColor(AppTheme.Colors.textPrimary)

                        if canClaim {
                            HStack(spacing: 6) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(AppTheme.Colors.accentGold)
                                Text("+\(gameData.dailyRewardAmount()) coins")
                                    .font(AppTheme.Typography.callout())
                                    .foregroundColor(AppTheme.Colors.success)
                                Text("• Tap to claim")
                                    .font(AppTheme.Typography.callout())
                                    .foregroundColor(.white.opacity(0.55))
                            }
                        } else {
                            Text("Already claimed today")
                                .font(AppTheme.Typography.callout())
                                .foregroundColor(AppTheme.Colors.textTertiary)
                        }

                        // Streak indicator
                        if gameData.dailyStreak > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(Color(red: 1.0, green: 0.55, blue: 0.20))
                                Text("Day \(gameData.dailyStreak) streak")
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.65))
                            }
                        }
                    }

                    Spacer()

                    if canClaim {
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 20))
                            .foregroundColor(AppTheme.Colors.accentGold)
                            .shadow(color: AppTheme.Colors.accentGold.opacity(0.5), radius: 6)
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.vertical, AppTheme.Spacing.md)
            }
            .shadow(color: canClaim ? AppTheme.Colors.accentGold.opacity(0.18) : .black.opacity(0.12),
                    radius: canClaim ? 18 : 10, x: 0, y: 5)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(!canClaim)
    }

    // MARK: - Quick Actions

    private var actionSection: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            PrimaryButton("Play Now", icon: "play.fill") {
                viewModel.navigate(to: .gameModes, tab: .home)
            }
            SecondaryButton("Tutorial", icon: "book.fill") {
                viewModel.navigate(to: .tutorial, tab: .home)
            }
        }
    }

    // MARK: - Stats

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            Text("Your Stats")
                .font(AppTheme.Typography.headline())
                .foregroundColor(.white.opacity(0.75))
                .tracking(0.5)
                .padding(.horizontal, AppTheme.Spacing.sm)

            HStack(spacing: AppTheme.Spacing.sm) {
                StatCard(
                    title: "Best",
                    value: "\(gameData.highScore)",
                    icon: "trophy.fill",
                    color: AppTheme.Colors.accentGold
                )
                StatCard(
                    title: "Games",
                    value: "\(gameData.gamesPlayed)",
                    icon: "gamecontroller.fill",
                    color: AppTheme.Colors.accentCyan
                )
                StatCard(
                    title: "Blocks",
                    value: "\(gameData.totalBlocksPlaced)",
                    icon: "square.stack.3d.up.fill",
                    color: Color(red: 0.65, green: 0.48, blue: 1.0)
                )
            }
        }
    }
}

// MARK: - StatCard

private struct StatCard: View {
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
                        .fill(Color.white.opacity(0.05))
                )
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .stroke(Color.white.opacity(0.22), lineWidth: 1)

            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(color.opacity(0.18))
                        .frame(width: 38, height: 38)
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(color)
                }
                Text(value)
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(title)
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.textTertiary)
            }
            .padding(AppTheme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .shadow(color: .black.opacity(0.14), radius: 10, x: 0, y: 4)
    }
}
