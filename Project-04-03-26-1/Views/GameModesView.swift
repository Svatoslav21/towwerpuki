//
//  GameModesView.swift
//  Project-04-03-26-1

import SwiftUI

struct GameModesView: View {
    @ObservedObject var viewModel: MainViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ModeSelectionContent(viewModel: viewModel)
            .background(CosmicBackground())
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    backButton { dismiss() }
                }
                ToolbarItem(placement: .principal) {
                    navTitle("Game Modes")
                }
            }
    }
}

// MARK: - BoosterSelectRow

struct BoosterSelectRow: View {
    let item: ShopItem
    let count: Int
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: AppTheme.Spacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isSelected
                              ? AppTheme.Colors.accentGold.opacity(0.22)
                              : Color.white.opacity(0.10))
                        .frame(width: 40, height: 40)
                    Image(systemName: item.icon)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(isSelected ? AppTheme.Colors.accentGold : AppTheme.Colors.textTertiary)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(AppTheme.Typography.callout())
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    Text("×\(count) in inventory")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.textTertiary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .fill(isSelected ? AppTheme.Colors.success.opacity(0.20) : Color.white.opacity(0.08))
                        .frame(width: 28, height: 28)
                    Image(systemName: isSelected ? "checkmark" : "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(isSelected ? AppTheme.Colors.success : AppTheme.Colors.textTertiary)
                }
            }
            .padding(AppTheme.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                            .fill(Color.white.opacity(isSelected ? 0.08 : 0.03))
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                    .stroke(
                        isSelected
                        ? AppTheme.Colors.success.opacity(0.50)
                        : Color.white.opacity(0.18),
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(0.10), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - ModeSelectionContent

struct ModeSelectionContent: View {
    @ObservedObject var viewModel: MainViewModel
    @ObservedObject private var gameData = GameData.shared
    @State private var selectedBoosters: Set<String> = []

    private let boosterIds = ["double_score", "slow_mo", "extra_life"]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.Spacing.xl) {
                boosterSection
                gameModesSection
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
    }

    // MARK: Booster section

    private var boosterSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            sectionHeader("Boosters", icon: "bolt.fill", color: AppTheme.Colors.accentGold)

            let available = boosterIds.filter { gameData.boosterCount($0) > 0 }

            if available.isEmpty {
                emptyBoosterCard
            } else {
                ForEach(available, id: \.self) { id in
                    if let item = gameData.shopItems.first(where: { $0.id == id }) {
                        BoosterSelectRow(
                            item: item,
                            count: gameData.boosterCount(id),
                            isSelected: selectedBoosters.contains(id)
                        ) {
                            withAnimation(AppTheme.Animation.spring) {
                                if selectedBoosters.contains(id) {
                                    selectedBoosters.remove(id)
                                } else {
                                    selectedBoosters.insert(id)
                                }
                            }
                            GameData.shared.playHaptic(.light)
                            GameData.shared.playSound(.buttonTap)
                        }
                    }
                }
            }
        }
    }

    private var emptyBoosterCard: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: "bag.fill")
                .font(.title3)
                .foregroundColor(AppTheme.Colors.textTertiary)
                .frame(width: 40, height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                )
            Text("No boosters — buy some in the Shop")
                .font(AppTheme.Typography.callout())
                .foregroundColor(AppTheme.Colors.textSecondary)
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
    }

    // MARK: Game modes section

    private var gameModesSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            sectionHeader("Select Mode", icon: "square.stack.3d.up.fill", color: AppTheme.Colors.accentCyan)

            ForEach(GameMode.allCases) { mode in
                ModeCard(mode: mode) {
                    GameData.shared.playHaptic(.medium)
                    GameData.shared.playSound(.buttonTap)
                    viewModel.startGame(mode: mode, activeBoosters: selectedBoosters)
                }
            }
        }
    }

    private func sectionHeader(_ text: String, icon: String, color: Color) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
            Text(text)
                .font(AppTheme.Typography.headline())
                .foregroundColor(.white.opacity(0.80))
        }
    }
}

// MARK: - ModeCard

private struct ModeCard: View {
    let mode: GameMode
    let action: () -> Void

    private var tint: Color {
        switch mode {
        case .classic: return AppTheme.Colors.accentCyan
        case .speed:   return Color(red: 1.0, green: 0.48, blue: 0.28)
        case .zen:     return AppTheme.Colors.success
        }
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                            .fill(tint.opacity(0.06))
                    )

                // Border
                RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [tint.opacity(0.45), Color.white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )

                // Content
                HStack(spacing: AppTheme.Spacing.lg) {
                    // Icon container
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(tint.opacity(0.18))
                            .frame(width: 56, height: 56)
                        Image(systemName: mode.icon)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(tint)
                    }

                    VStack(alignment: .leading, spacing: 5) {
                        Text(mode.title)
                            .font(AppTheme.Typography.headline())
                            .foregroundColor(AppTheme.Colors.textPrimary)
                        Text(mode.description)
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.textTertiary)
                    }

                    Spacer()

                    // Play arrow
                    ZStack {
                        Circle()
                            .fill(tint.opacity(0.18))
                            .frame(width: 36, height: 36)
                        Image(systemName: "play.fill")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(tint)
                    }
                }
                .padding(AppTheme.Spacing.lg)
            }
            .shadow(color: tint.opacity(0.15), radius: 14, x: 0, y: 5)
            .shadow(color: .black.opacity(0.12), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Shared toolbar helpers

func backButton(action: @escaping () -> Void) -> some View {
    Button(action: action) {
        ZStack {
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 34, height: 34)
            Image(systemName: "chevron.left")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}

func navTitle(_ text: String) -> some View {
    Text(text)
        .font(AppTheme.Typography.headline())
        .foregroundColor(AppTheme.Colors.textPrimary)
}
