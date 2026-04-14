//
//  MainViewModel.swift
//  Project-04-03-26-1
//

import SwiftUI
import Combine

enum AppTab: Int, CaseIterable {
    case home = 0
    case play = 1
    case leaderboard = 2
    case profile = 3
}

enum NavigationDestination: Hashable {
    case game
    case gameOver
    case settings
    case shop
    case achievements
    case statistics
    case tutorial
    case gameModes
}

@MainActor
final class MainViewModel: ObservableObject {
    @Published var selectedTab: AppTab = .home
    @Published var homePath = NavigationPath()
    @Published var playPath = NavigationPath()
    @Published var leaderboardPath = NavigationPath()
    @Published var profilePath = NavigationPath()
    
    let gameViewModel: GameViewModel
    
    private(set) var currentGameMode: GameMode = .classic
    
    init() {
        _ = GameData.shared
        self.gameViewModel = GameViewModel()
    }
    
    func startGame(mode: GameMode = .classic, activeBoosters: Set<String> = []) {
        currentGameMode = mode
        
        var consumedBoosters: Set<String> = []
        for boosterId in activeBoosters {
            if GameData.shared.useBooster(boosterId) {
                consumedBoosters.insert(boosterId)
            }
        }
        gameViewModel.reset()
        gameViewModel.setMode(mode)
        gameViewModel.setActiveBoosters(consumedBoosters)
        selectedTab = .play
        playPath.append(NavigationDestination.game)
    }
    
    func restartGame() {
        gameViewModel.pendingRestart = true   // prevents onDisappear race condition
        gameViewModel.reset()
        gameViewModel.setMode(currentGameMode)
        gameViewModel.setActiveBoosters([])
        playPath = NavigationPath()
        playPath.append(NavigationDestination.game)
    }
    
    func showGameOver() {
        playPath.append(NavigationDestination.gameOver)
    }
    
    func popPlayToRoot() {
        playPath = NavigationPath()
    }
    
    func navigate(to destination: NavigationDestination, tab: AppTab = .home) {
        selectedTab = tab
        switch tab {
        case .home: homePath.append(destination)
        case .play: playPath.append(destination)
        case .leaderboard: leaderboardPath.append(destination)
        case .profile: profilePath.append(destination)
        }
    }
    
    func reset() {
        homePath = NavigationPath()
        playPath = NavigationPath()
        leaderboardPath = NavigationPath()
        profilePath = NavigationPath()
        gameViewModel.reset()
    }
}
