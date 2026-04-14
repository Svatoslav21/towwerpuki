//
//  SettingsView.swift
//  Project-04-03-26-1

import SwiftUI

struct SettingsView: View {
    @ObservedObject private var gameData = GameData.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.Spacing.xl) {
                // Toggles card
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

                    VStack(spacing: 0) {
                        SettingsRow(
                            title: "Sound",
                            subtitle: "In-game sound effects",
                            icon: "speaker.wave.2.fill",
                            color: AppTheme.Colors.accentCyan
                        ) {
                            Toggle("", isOn: $gameData.soundEnabled)
                                .labelsHidden()
                                .tint(AppTheme.Colors.accentBlueLight)
                                .onChange(of: gameData.soundEnabled) { _, _ in gameData.saveSettings() }
                        }

                        Divider()
                            .background(Color.white.opacity(0.12))
                            .padding(.horizontal, AppTheme.Spacing.md)

                        SettingsRow(
                            title: "Haptics",
                            subtitle: "Vibration feedback",
                            icon: "iphone.radiowaves.left.and.right",
                            color: Color(red: 0.65, green: 0.48, blue: 1.0)
                        ) {
                            Toggle("", isOn: $gameData.hapticsEnabled)
                                .labelsHidden()
                                .tint(AppTheme.Colors.accentBlueLight)
                                .onChange(of: gameData.hapticsEnabled) { _, _ in gameData.saveSettings() }
                        }
                    }
                }
                .shadow(color: .black.opacity(0.14), radius: 12, x: 0, y: 5)

                // Version label
                VStack(spacing: AppTheme.Spacing.xs) {
                    Image(systemName: "square.stack.3d.up.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.white.opacity(0.30))
                    Text("Tower Rush")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.40))
                    Text("Version 1.0")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(.white.opacity(0.28))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, AppTheme.Spacing.xl)
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .background(CosmicBackground())
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { backButton { dismiss() } }
            ToolbarItem(placement: .principal) { navTitle("Settings") }
        }
    }
}

// MARK: - SettingsRow

private struct SettingsRow<T: View>: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    @ViewBuilder let content: () -> T

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(color.opacity(0.18))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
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
            content()
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, 14)
    }
}
