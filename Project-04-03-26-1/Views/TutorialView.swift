//
//  TutorialView.swift
//  Project-04-03-26-1

import SwiftUI

struct TutorialView: View {
    @Environment(\.dismiss) private var dismiss

    private let steps: [(String, String, String, Color)] = [
        ("1", "The block moves left and right",       "arrow.left.and.right",      AppTheme.Colors.accentCyan),
        ("2", "Tap at exactly the right moment",      "hand.tap.fill",             AppTheme.Colors.accentGold),
        ("3", "Align it with the block below",        "square.stack.3d.up.fill",   Color(red: 0.65, green: 0.48, blue: 1.0)),
        ("4", "The higher the tower, the more points","arrow.up.circle.fill",      AppTheme.Colors.success)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.Spacing.xl) {
                // Header
                VStack(spacing: AppTheme.Spacing.sm) {
                    Text("How to Play")
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(
                            colors: [.white, .white.opacity(0.85)],
                            startPoint: .leading, endPoint: .trailing
                        ))
                    Text("Master the basics in 4 steps")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .tracking(0.8)
                        .foregroundColor(.white.opacity(0.52))
                }
                .frame(maxWidth: .infinity)

                // Steps
                VStack(spacing: AppTheme.Spacing.md) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                        TutorialStepCard(number: step.0, text: step.1, icon: step.2, color: step.3)
                            .offset(y: 0)
                    }
                }

                PrimaryButton("Got It!", icon: "checkmark.circle.fill") {
                    dismiss()
                }
                .padding(.top, AppTheme.Spacing.sm)
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .background(CosmicBackground())
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { backButton { dismiss() } }
            ToolbarItem(placement: .principal) { navTitle("Tutorial") }
        }
    }
}

// MARK: - TutorialStepCard

private struct TutorialStepCard: View {
    let number: String
    let text: String
    let icon: String
    let color: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                        .fill(color.opacity(0.05))
                )
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [color.opacity(0.40), Color.white.opacity(0.08)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )

            HStack(spacing: AppTheme.Spacing.lg) {
                // Step number badge
                ZStack {
                    Circle()
                        .fill(color.opacity(0.20))
                        .frame(width: 52, height: 52)
                    Circle()
                        .stroke(color.opacity(0.40), lineWidth: 1.5)
                        .frame(width: 52, height: 52)
                    Text(number)
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundColor(color)
                }
                .shadow(color: color.opacity(0.30), radius: 8)

                Text(text)
                    .font(AppTheme.Typography.headline())
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(color.opacity(0.70))
            }
            .padding(AppTheme.Spacing.lg)
        }
        .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 4)
    }
}
