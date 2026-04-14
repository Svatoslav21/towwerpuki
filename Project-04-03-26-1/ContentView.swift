//
//  ContentView.swift
//  Project-04-03-26-1

import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var mainViewModel = MainViewModel()

    var body: some View {
        TabView(selection: $mainViewModel.selectedTab) {
            NavigationStack(path: $mainViewModel.homePath) {
                HomeView(viewModel: mainViewModel)
                    .navigationDestination(for: NavigationDestination.self) { destinationView($0) }
            }
            .tag(AppTab.home)
            .tabItem { Label("Home",    systemImage: "house.fill") }

            NavigationStack(path: $mainViewModel.playPath) {
                PlayView(viewModel: mainViewModel)
                    .navigationDestination(for: NavigationDestination.self) { destinationView($0) }
            }
            .tag(AppTab.play)
            .tabItem { Label("Play",    systemImage: "gamecontroller.fill") }

            NavigationStack(path: $mainViewModel.leaderboardPath) {
                LeaderboardView(viewModel: mainViewModel)
                    .navigationDestination(for: NavigationDestination.self) { destinationView($0) }
            }
            .tag(AppTab.leaderboard)
            .tabItem { Label("Records", systemImage: "trophy.fill") }

            NavigationStack(path: $mainViewModel.profilePath) {
                ProfileView(viewModel: mainViewModel)
                    .navigationDestination(for: NavigationDestination.self) { destinationView($0) }
            }
            .tag(AppTab.profile)
            .tabItem { Label("Profile", systemImage: "person.fill") }
        }
        .tint(AppTheme.Colors.accentGold)
        .preferredColorScheme(.dark)
        .onAppear { configureAppearance() }
    }

    @ViewBuilder
    private func destinationView(_ dest: NavigationDestination) -> some View {
        switch dest {
        case .gameModes:   GameModesView(viewModel: mainViewModel)
        case .game:        GameView(viewModel: mainViewModel.gameViewModel, mainViewModel: mainViewModel)
        case .gameOver:    GameOverView(gameViewModel: mainViewModel.gameViewModel, mainViewModel: mainViewModel)
        case .settings:    SettingsView()
        case .shop:        ShopView()
        case .achievements: AchievementsView()
        case .statistics:  StatisticsView()
        case .tutorial:    TutorialView()
        }
    }

    private func configureAppearance() {
        // Tab bar — translucent, coloured
        let tabBG = UIColor(AppTheme.Colors.backgroundMid).withAlphaComponent(0.96)
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = tabBG
        tabAppearance.shadowColor = UIColor.black.withAlphaComponent(0.15)

        // Selected icon/label
        let selected = UIColor(AppTheme.Colors.accentGold)
        let deselected = UIColor.white.withAlphaComponent(0.45)

        for state in [tabAppearance.stackedLayoutAppearance,
                      tabAppearance.inlineLayoutAppearance,
                      tabAppearance.compactInlineLayoutAppearance] {
            state.selected.iconColor   = selected
            state.normal.iconColor     = deselected
            state.selected.titleTextAttributes = [.foregroundColor: selected]
            state.normal.titleTextAttributes   = [.foregroundColor: deselected]
        }

        UITabBar.appearance().standardAppearance    = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance  = tabAppearance

        // Navigation bar — transparent / blurred
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithTransparentBackground()
        navAppearance.backgroundColor = UIColor(AppTheme.Colors.backgroundDark).withAlphaComponent(0.72)
        navAppearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
        ]

        UINavigationBar.appearance().standardAppearance   = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance    = navAppearance
    }
}

#Preview {
    ContentView()
}
