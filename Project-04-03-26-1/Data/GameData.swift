//
//  GameData.swift
//  Project-04-03-26-1
//

import Foundation
import Combine
import UIKit
import AudioToolbox

enum SoundEvent {
    case blockPlaced
    case multiplierUp
    case gameOver
    case buttonTap
    case dailyClaim
    case purchase
}

@MainActor
final class GameData: ObservableObject {
    static let shared: GameData = {
        let instance = GameData()
        instance.initialize()
        return instance
    }()
    
    private(set) var isInitialized = false
    @Published private(set) var highScore: Int = 0
    @Published private(set) var totalCoins: Int = 0
    @Published private(set) var totalCoinsEarned: Int = 0
    @Published private(set) var gamesPlayed: Int = 0
    @Published private(set) var totalBlocksPlaced: Int = 0
    @Published var soundEnabled: Bool = true
    @Published var hapticsEnabled: Bool = true
    @Published private(set) var lastDailyRewardDate: Date?
    @Published private(set) var dailyStreak: Int = 0
    @Published private(set) var unlockedAchievements: Set<String> = []
    @Published private(set) var boosterInventory: [String: Int] = [:]
    @Published private(set) var goldenBlockEnabled: Bool = false
    
    let achievements: [Achievement] = [
        Achievement(id: "first_game", title: "First Step", description: "Play your first game", icon: "star.fill", target: 1, reward: 50),
        Achievement(id: "blocks_10", title: "Builder", description: "Place 10 blocks", icon: "square.stack.fill", target: 10, reward: 100),
        Achievement(id: "blocks_50", title: "Tower Master", description: "Place 50 blocks", icon: "building.2.fill", target: 50, reward: 250),
        Achievement(id: "blocks_100", title: "Legend", description: "Place 100 blocks", icon: "crown.fill", target: 100, reward: 500),
        Achievement(id: "score_100", title: "Century", description: "Score 100 points", icon: "100.circle.fill", target: 100, reward: 75),
        Achievement(id: "score_500", title: "Five Hundred", description: "Score 500 points", icon: "500.circle.fill", target: 500, reward: 200),
        Achievement(id: "games_10", title: "Regular Player", description: "Play 10 games", icon: "gamecontroller.fill", target: 10, reward: 150),
        Achievement(id: "streak_3", title: "On a Roll", description: "3 days in a row", icon: "flame.fill", target: 3, reward: 100),
        Achievement(id: "streak_7", title: "Full Week", description: "7 days in a row", icon: "calendar", target: 7, reward: 300)
    ]
    
    let shopItems: [ShopItem] = [
        ShopItem(id: "double_score", name: "x2 Score", description: "Double points for 1 game", icon: "2.circle.fill", price: 50, type: .booster),
        ShopItem(id: "slow_mo", name: "Slow Motion", description: "Slower blocks for 1 game", icon: "tortoise.fill", price: 75, type: .booster),
        ShopItem(id: "extra_life", name: "Extra Chance", description: "Forgives 1 bad placement", icon: "heart.fill", price: 100, type: .booster),
        ShopItem(id: "golden_block", name: "Golden Block", description: "Golden block style forever", icon: "sparkles", price: 200, type: .cosmetic)
    ]
    
    private init() {}
    
    private func initialize() {
        guard !isInitialized else { return }
        loadAll()
        isInitialized = true
    }
    
    // MARK: - Sound & Haptics
    
    func playSound(_ event: SoundEvent) {
        guard soundEnabled else { return }
        let soundID: SystemSoundID
        switch event {
        case .blockPlaced:  soundID = 1104
        case .multiplierUp: soundID = 1025
        case .gameOver:     soundID = 1107
        case .buttonTap:    soundID = 1519
        case .dailyClaim:   soundID = 1025
        case .purchase:     soundID = 1519
        }
        AudioServicesPlaySystemSound(soundID)
    }
    
    func playHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        guard hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
    
    func playNotificationHaptic(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        guard hapticsEnabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }
    
    // MARK: - Score & Coins
    
    func updateHighScore(_ score: Int) {
        if score > highScore {
            highScore = score
            saveHighScore()
            checkAchievements()
        }
    }
    
    func addCoins(_ amount: Int) {
        totalCoins += amount
        totalCoinsEarned += amount
        saveTotalCoins()
    }
    
    func spendCoins(_ amount: Int) -> Bool {
        guard totalCoins >= amount else { return false }
        totalCoins -= amount
        saveTotalCoins()
        return true
    }
    
    // MARK: - Game Record
    
    func recordGame(score: Int, blocksPlaced: Int) {
        gamesPlayed += 1
        totalBlocksPlaced += blocksPlaced
        saveStats()
        checkAchievements()
    }
    
    // MARK: - Daily Reward
    
    func claimDailyReward() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let last = lastDailyRewardDate {
            let lastDay = calendar.startOfDay(for: last)
            let daysDiff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            
            if daysDiff == 0 { return }
            if daysDiff == 1 {
                dailyStreak += 1
            } else {
                dailyStreak = 1
            }
        } else {
            dailyStreak = 1
        }
        
        lastDailyRewardDate = today
        let reward = 50 + min(dailyStreak, 7) * 25
        addCoins(reward)
        saveDailyReward()
        playSound(.dailyClaim)
        playNotificationHaptic(.success)
    }
    
    func canClaimDailyReward() -> Bool {
        guard let last = lastDailyRewardDate else { return true }
        let calendar = Calendar.current
        return !calendar.isDateInToday(last)
    }
    
    func dailyRewardAmount() -> Int {
        let nextStreak = canClaimDailyReward() ? (dailyStreak + 1) : dailyStreak
        return 50 + min(nextStreak, 7) * 25
    }
    
    // MARK: - Achievements
    
    private func checkAchievements() {
        for achievement in achievements {
            let progress = progressForAchievement(achievement)
            if progress >= achievement.target && !unlockedAchievements.contains(achievement.id) {
                unlockedAchievements.insert(achievement.id)
                addCoins(achievement.reward)
            }
        }
        saveAchievements()
    }
    
    func progressForAchievement(_ achievement: Achievement) -> Int {
        switch achievement.id {
        case "first_game", "games_10": return gamesPlayed
        case "blocks_10", "blocks_50", "blocks_100": return totalBlocksPlaced
        case "score_100", "score_500": return highScore
        case "streak_3", "streak_7": return dailyStreak
        default: return 0
        }
    }
    
    func isAchievementUnlocked(_ id: String) -> Bool {
        unlockedAchievements.contains(id)
    }
    
    // MARK: - Inventory
    
    func addBooster(_ id: String, count: Int = 1) {
        boosterInventory[id, default: 0] += count
        saveInventory()
    }
    
    func useBooster(_ id: String) -> Bool {
        guard let count = boosterInventory[id], count > 0 else { return false }
        boosterInventory[id] = count - 1
        if boosterInventory[id] == 0 { boosterInventory.removeValue(forKey: id) }
        saveInventory()
        return true
    }
    
    func boosterCount(_ id: String) -> Int {
        boosterInventory[id] ?? 0
    }
    
    func purchaseCosmetic(_ id: String) {
        if id == "golden_block" {
            goldenBlockEnabled = true
        }
        saveInventory()
    }
    
    // MARK: - Persistence
    
    private func loadAll() {
        loadHighScore()
        loadTotalCoins()
        loadStats()
        loadSettings()
        loadDailyReward()
        loadAchievements()
        loadInventory()
    }
    
    private func loadHighScore() {
        highScore = UserDefaults.standard.integer(forKey: "tr_high_score")
    }
    
    private func saveHighScore() {
        UserDefaults.standard.set(highScore, forKey: "tr_high_score")
    }
    
    private func loadTotalCoins() {
        totalCoins = UserDefaults.standard.integer(forKey: "tr_total_coins")
        totalCoinsEarned = UserDefaults.standard.integer(forKey: "tr_total_coins_earned")
    }
    
    private func saveTotalCoins() {
        UserDefaults.standard.set(totalCoins, forKey: "tr_total_coins")
        UserDefaults.standard.set(totalCoinsEarned, forKey: "tr_total_coins_earned")
    }
    
    private func loadStats() {
        gamesPlayed = UserDefaults.standard.integer(forKey: "tr_games_played")
        totalBlocksPlaced = UserDefaults.standard.integer(forKey: "tr_total_blocks")
    }
    
    private func saveStats() {
        UserDefaults.standard.set(gamesPlayed, forKey: "tr_games_played")
        UserDefaults.standard.set(totalBlocksPlaced, forKey: "tr_total_blocks")
    }
    
    private func loadSettings() {
        soundEnabled = UserDefaults.standard.object(forKey: "tr_sound") as? Bool ?? true
        hapticsEnabled = UserDefaults.standard.object(forKey: "tr_haptics") as? Bool ?? true
    }
    
    func saveSettings() {
        UserDefaults.standard.set(soundEnabled, forKey: "tr_sound")
        UserDefaults.standard.set(hapticsEnabled, forKey: "tr_haptics")
    }
    
    private func loadDailyReward() {
        lastDailyRewardDate = UserDefaults.standard.object(forKey: "tr_last_daily") as? Date
        dailyStreak = UserDefaults.standard.integer(forKey: "tr_daily_streak")
    }
    
    private func saveDailyReward() {
        UserDefaults.standard.set(lastDailyRewardDate, forKey: "tr_last_daily")
        UserDefaults.standard.set(dailyStreak, forKey: "tr_daily_streak")
    }
    
    private func loadAchievements() {
        if let ids = UserDefaults.standard.stringArray(forKey: "tr_achievements") {
            unlockedAchievements = Set(ids)
        }
    }
    
    private func saveAchievements() {
        UserDefaults.standard.set(Array(unlockedAchievements), forKey: "tr_achievements")
    }
    
    private func loadInventory() {
        if let data = UserDefaults.standard.data(forKey: "tr_booster_inventory"),
           let dict = try? JSONDecoder().decode([String: Int].self, from: data) {
            boosterInventory = dict
        }
        goldenBlockEnabled = UserDefaults.standard.bool(forKey: "tr_golden_block")
    }
    
    private func saveInventory() {
        if let data = try? JSONEncoder().encode(boosterInventory) {
            UserDefaults.standard.set(data, forKey: "tr_booster_inventory")
        }
        UserDefaults.standard.set(goldenBlockEnabled, forKey: "tr_golden_block")
    }
}
