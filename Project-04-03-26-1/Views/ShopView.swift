//
//  ShopView.swift
//  Project-04-03-26-1

import SwiftUI

struct ShopView: View {
    @ObservedObject private var gameData = GameData.shared
    @Environment(\.dismiss) private var dismiss
    @State private var purchasedMessage: String?

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.Spacing.xl) {
                // Balance header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Balance")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .tracking(1.2)
                            .foregroundColor(.white.opacity(0.52))
                        CoinDisplay(amount: gameData.totalCoins, size: .large)
                    }
                    Spacer()
                }

                // Items
                VStack(spacing: AppTheme.Spacing.md) {
                    ForEach(gameData.shopItems) { item in
                        ShopItemRow(item: item, gameData: gameData) {
                            handlePurchase(item: item)
                        }
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .background(CosmicBackground())
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { backButton { dismiss() } }
            ToolbarItem(placement: .principal) { navTitle("Shop") }
        }
        .overlay(alignment: .top) {
            if let msg = purchasedMessage {
                purchaseToast(msg)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, AppTheme.Spacing.md)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation(AppTheme.Animation.standard) { purchasedMessage = nil }
                        }
                    }
            }
        }
    }

    private func handlePurchase(item: ShopItem) {
        if item.type == .cosmetic {
            guard item.id == "golden_block",
                  !gameData.goldenBlockEnabled,
                  gameData.spendCoins(item.price) else {
                gameData.playNotificationHaptic(.error)
                return
            }
            gameData.purchaseCosmetic(item.id)
        } else {
            guard gameData.spendCoins(item.price) else {
                gameData.playNotificationHaptic(.error)
                return
            }
            gameData.addBooster(item.id)
        }
        withAnimation(AppTheme.Animation.spring) {
            purchasedMessage = "✓  Purchased: \(item.name)"
        }
        gameData.playSound(.purchase)
        gameData.playNotificationHaptic(.success)
    }

    private func purchaseToast(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundColor(.white)
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.vertical, AppTheme.Spacing.md)
            .background(
                Capsule()
                    .fill(AppTheme.Colors.success)
                    .shadow(color: AppTheme.Colors.success.opacity(0.45), radius: 12, x: 0, y: 4)
            )
    }
}

// MARK: - ShopItemRow

private struct ShopItemRow: View {
    let item: ShopItem
    @ObservedObject var gameData: GameData
    let onPurchase: () -> Void

    private var isOwned: Bool {
        item.type == .cosmetic && item.id == "golden_block" && gameData.goldenBlockEnabled
    }

    private var canBuy: Bool {
        !isOwned && gameData.totalCoins >= item.price
    }

    private var itemColor: Color {
        switch item.id {
        case "double_score": return AppTheme.Colors.accentGold
        case "slow_mo":      return AppTheme.Colors.accentCyan
        case "extra_life":   return AppTheme.Colors.danger
        case "golden_block": return Color(red: 0.97, green: 0.80, blue: 0.28)
        default:             return AppTheme.Colors.accentCyan
        }
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                        .fill(Color.white.opacity(0.05))
                )
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.35), Color.white.opacity(0.08)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )

            HStack(spacing: AppTheme.Spacing.md) {
                // Icon tile
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(itemColor.opacity(0.20))
                        .frame(width: 54, height: 54)
                    Image(systemName: item.icon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(itemColor)
                }
                .shadow(color: itemColor.opacity(0.25), radius: 8, x: 0, y: 3)

                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(AppTheme.Typography.headline())
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    Text(item.description)
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.textTertiary)

                    if item.type == .booster {
                        let count = gameData.boosterCount(item.id)
                        if count > 0 {
                            inventoryBadge(count: count)
                        }
                    } else if isOwned {
                        ownedBadge
                    }
                }

                Spacer()

                // Price + Buy
                VStack(spacing: 8) {
                    pricePill
                    buyButton
                }
            }
            .padding(AppTheme.Spacing.md)
        }
        .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 4)
    }

    private var pricePill: some View {
        HStack(spacing: 4) {
            CoinView(size: 16)
            Text("\(item.price)")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(canBuy ? AppTheme.Colors.textPrimary : AppTheme.Colors.textTertiary)
        }
    }

    private var buyButton: some View {
        Button(action: onPurchase) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(canBuy
                          ? LinearGradient(
                                colors: [AppTheme.Colors.accentBlueLight, AppTheme.Colors.accentBlueDark],
                                startPoint: .top, endPoint: .bottom
                            )
                          : LinearGradient(
                                colors: [Color.white.opacity(0.10), Color.white.opacity(0.06)],
                                startPoint: .top, endPoint: .bottom
                            )
                    )
                    .frame(width: 64, height: 34)
                Text(isOwned ? "Owned" : "Buy")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(canBuy ? .white : .white.opacity(0.35))
            }
        }
        .disabled(!canBuy)
        .buttonStyle(ScaleButtonStyle())
        .shadow(color: canBuy ? AppTheme.Colors.accentBlue.opacity(0.40) : .clear, radius: 8, x: 0, y: 3)
    }

    private func inventoryBadge(count: Int) -> some View {
        HStack(spacing: 4) {
            Image(systemName: "bag.fill")
                .font(.system(size: 10))
            Text("×\(count) owned")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
        }
        .foregroundColor(AppTheme.Colors.accentCyan)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(
            Capsule()
                .fill(AppTheme.Colors.accentCyan.opacity(0.15))
                .overlay(Capsule().stroke(AppTheme.Colors.accentCyan.opacity(0.35), lineWidth: 1))
        )
    }

    private var ownedBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "checkmark")
                .font(.system(size: 10, weight: .bold))
            Text("Owned")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
        }
        .foregroundColor(AppTheme.Colors.success)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(
            Capsule()
                .fill(AppTheme.Colors.success.opacity(0.15))
                .overlay(Capsule().stroke(AppTheme.Colors.success.opacity(0.35), lineWidth: 1))
        )
    }
}
