//
//  PlayView.swift
//  Project-04-03-26-1

import SwiftUI

struct PlayView: View {
    @ObservedObject var viewModel: MainViewModel

    var body: some View {
        ZStack {
            CosmicBackground()
            VStack(spacing: 0) {
                // Hero header
                VStack(spacing: AppTheme.Spacing.xs) {
                    Text("Choose Mode")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(
                            colors: [.white, .white.opacity(0.88)],
                            startPoint: .leading, endPoint: .trailing
                        ))
                    Text("Every mode is a new challenge")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .tracking(1.2)
                        .foregroundColor(.white.opacity(0.55))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.md)

                ModeSelectionContent(viewModel: viewModel)
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
    }
}
