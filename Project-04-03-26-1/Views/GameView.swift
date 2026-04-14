//
//  GameView.swift
//  Project-04-03-26-1

import SwiftUI
import UIKit

struct GameView: View {
    @ObservedObject var viewModel: GameViewModel
    @ObservedObject var mainViewModel: MainViewModel
    @ObservedObject private var gameData = GameData.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            CosmicBackground()

            VStack(spacing: 0) {
                gameHeader
                gameArea
            }
            .onAppear {
                viewModel.screenWidth = UIScreen.main.bounds.width
                viewModel.startGame()
            }
            .onDisappear {
                // If restartGame() was called, new GameView already started —
                // skip reset to avoid killing the newly launched game.
                if viewModel.pendingRestart {
                    viewModel.pendingRestart = false
                    return
                }
                if viewModel.phase != .gameOver {
                    viewModel.reset()
                }
            }
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    backButton {
                        viewModel.reset()
                        dismiss()
                    }
                }
            }

            // Multiplier burst overlay
            if viewModel.showMultiplierAnimation {
                MultiplierOverlay(value: viewModel.multiplierValue)
                    .transition(
                        .asymmetric(
                            insertion:  .scale(scale: 0.4).combined(with: .opacity),
                            removal:    .scale(scale: 1.2).combined(with: .opacity)
                        )
                    )
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                            withAnimation(.easeOut(duration: 0.28)) {
                                viewModel.showMultiplierAnimation = false
                            }
                        }
                    }
            }
        }
        .onChange(of: viewModel.phase) { _, newPhase in
            if newPhase == .gameOver { mainViewModel.showGameOver() }
        }
    }

    // MARK: - Header

    private var gameHeader: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center) {
                // Score pill (left-centered)
                HStack(spacing: 6) {
                    CoinView(size: 20)
                    Text("\(viewModel.score)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .monospacedDigit()
                }
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(Capsule().fill(Color.white.opacity(0.07)))
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.22), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.14), radius: 8, x: 0, y: 3)

                Spacer()

                // Multiplier badge
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay(Circle().fill(Color.white.opacity(0.08)))
                        .frame(width: 50, height: 50)
                    Circle()
                        .stroke(Color.white.opacity(0.22), lineWidth: 1)
                        .frame(width: 50, height: 50)
                    Text("×\(viewModel.multiplier)")
                        .font(.system(size: 17, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(
                            colors: [AppTheme.Colors.accentGold, AppTheme.Colors.accentGoldDark],
                            startPoint: .top, endPoint: .bottom
                        ))
                }
                .shadow(color: AppTheme.Colors.accentGold.opacity(0.25), radius: 8, x: 0, y: 2)
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.vertical, AppTheme.Spacing.md)

            // Tap hint
            Text("Tap to place the block")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .tracking(1.0)
                .foregroundColor(.white.opacity(0.45))
                .padding(.bottom, AppTheme.Spacing.sm)
        }
    }

    // MARK: - Game area (logic untouched)

    private var gameArea: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                ScrollViewReader { proxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 2) {
                            ForEach(viewModel.towerBlocks) { block in
                                BlockView(block: block, useGoldenStyle: gameData.goldenBlockEnabled)
                                    .offset(x: block.offset)
                            }
                            .frame(maxWidth: .infinity)
                            Spacer(minLength: 200)
                        }
                        .padding(.horizontal, (geo.size.width - 140) / 2)
                        .id("tower")
                    }
                    .onChange(of: viewModel.towerBlocks.count) { _, _ in
                        withAnimation(.easeOut(duration: 0.2)) {
                            proxy.scrollTo("tower", anchor: .bottom)
                        }
                    }
                }

                if let block = viewModel.currentBlock, viewModel.phase == .playing {
                    BlockView(block: block, useGoldenStyle: gameData.goldenBlockEnabled)
                        .offset(x: viewModel.currentBlockOffset)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                if viewModel.phase == .playing { viewModel.tapToPlace() }
            }
            .onAppear {
                viewModel.screenWidth = geo.size.width
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Multiplier Overlay

private struct MultiplierOverlay: View {
    let value: Int

    var body: some View {
        VStack(spacing: 4) {
            Text("×\(value)")
                .font(.system(size: 88, weight: .black, design: .rounded))
                .foregroundStyle(LinearGradient(
                    stops: [
                        .init(color: Color(red: 1.0, green: 0.96, blue: 0.60), location: 0.0),
                        .init(color: AppTheme.Colors.accentGold,               location: 0.5),
                        .init(color: AppTheme.Colors.accentGoldDark,            location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .shadow(color: AppTheme.Colors.accentGold.opacity(0.95), radius: 24)
                .shadow(color: .black.opacity(0.35), radius: 10, y: 6)

            Text("MULTIPLIER!")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .tracking(3.0)
                .foregroundColor(.white.opacity(0.75))
        }
    }
}
