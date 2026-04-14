

import SwiftUI
import Combine

@MainActor
final class GameViewModel: ObservableObject {
    @Published var towerBlocks: [TowerBlock] = []
    @Published var currentBlock: TowerBlock?
    @Published var score: Int = 0
    @Published var multiplier: Int = 1
    @Published var phase: GamePhase = .ready
    @Published var showMultiplierAnimation: Bool = false
    @Published var multiplierValue: Int = 1
    @Published private(set) var currentBlockOffset: CGFloat = 0
    
    var screenWidth: CGFloat = UIScreen.main.bounds.width
    var pendingRestart: Bool = false
    
    private let baseWidth: CGFloat = 120
    private let minWidth: CGFloat = 40
    private var speed: CGFloat = 2.5
    private let platformWidth: CGFloat = 140
    private var minOverlap: CGFloat = 0.3
    private var gameMode: GameMode = .classic
    private var activeBoosters: Set<String> = []
    private var extraLifeUsed: Bool = false
    
    private var currentOffset: CGFloat = 0
    private var direction: CGFloat = 1
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    private let gameData = GameData.shared
    
    init() {
        _ = GameData.shared
    }
    
    func setMode(_ mode: GameMode) {
        gameMode = mode
        switch mode {
        case .classic:
            speed = 2.5
            minOverlap = 0.3
        case .speed:
            speed = 4.0
            minOverlap = 0.35
        case .zen:
            speed = 2.0
            minOverlap = 0.15
        }
    }
    
    func setActiveBoosters(_ boosters: Set<String>) {
        activeBoosters = boosters
        if activeBoosters.contains("slow_mo") {
            speed *= 0.5
        }
    }
    
    func startGame() {
        reset()
        phase = .playing
        addBaseBlock()
        spawnNewBlock()
        startMovement()
    }
    
    func tapToPlace() {
        guard phase == .playing, currentBlock != nil else { return }
        
        let (overlapRatio, overlapWidth, overlapCenter) = calculateOverlap()
        if overlapRatio < minOverlap {
            if activeBoosters.contains("extra_life"), !extraLifeUsed {
                extraLifeUsed = true
                gameData.playHaptic(.heavy)
                gameData.playSound(.blockPlaced)
                spawnNewBlock()
                return
            }
            endGame()
            return
        }
        
        let newWidth = max(overlapWidth, minWidth)
        let newBlock = TowerBlock(
            width: newWidth,
            color: currentBlock!.color,
            offset: overlapCenter
        )
        
        towerBlocks.append(newBlock)
        
        var blockScore = multiplier * towerBlocks.count
        if activeBoosters.contains("double_score") {
            blockScore *= 2
        }
        score += blockScore
        
        let prevMultiplier = multiplier
        if towerBlocks.count % 5 == 0 && towerBlocks.count > 0 {
            multiplier = min(multiplier + 1, 100)
        }
        
        showMultiplierAnimation = true
        multiplierValue = multiplier
        
        if multiplier > prevMultiplier {
            gameData.playHaptic(.medium)
            gameData.playSound(.multiplierUp)
        } else {
            gameData.playHaptic(.light)
            gameData.playSound(.blockPlaced)
        }
        
        spawnNewBlock()
    }
    
    func reset() {
        timer?.invalidate()
        timer = nil
        towerBlocks = []
        currentBlock = nil
        score = 0
        multiplier = 1
        phase = .ready
        showMultiplierAnimation = false
        multiplierValue = 1
        currentOffset = 0
        currentBlockOffset = 0
        direction = 1
        extraLifeUsed = false
    }
    
    private func addBaseBlock() {
        let base = TowerBlock(
            width: platformWidth,
            color: .wood,
            offset: 0
        )
        towerBlocks = [base]
    }
    
    private func spawnNewBlock() {
        let lastWidth = towerBlocks.last?.width ?? platformWidth
        let newWidth = lastWidth * 0.92
        let color = BlockColor.allCases.randomElement() ?? .wood
        currentBlock = TowerBlock(width: newWidth, color: color)
        currentOffset = 0
        currentBlockOffset = 0
        direction = 1
    }
    
    private func startMovement() {
        timer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateMovement()
            }
        }
        RunLoop.main.add(timer!, forMode: .common)
    }
    
    private func updateMovement() {
        guard phase == .playing else { return }
        
        let halfWidth = screenWidth / 2
        currentOffset += direction * speed
        currentBlockOffset = currentOffset
        
        if currentOffset + (currentBlock?.width ?? 0) / 2 > halfWidth {
            direction = -1
        } else if currentOffset - (currentBlock?.width ?? 0) / 2 < -halfWidth {
            direction = 1
        }
    }
    
    private func calculateOverlap() -> (ratio: CGFloat, width: CGFloat, center: CGFloat) {
        guard let block = currentBlock, let last = towerBlocks.last else {
            return (0, 0, 0)
        }
        
        let blockLeft = currentOffset - block.width / 2
        let blockRight = currentOffset + block.width / 2
        let lastLeft = last.offset - last.width / 2
        let lastRight = last.offset + last.width / 2
        
        let overlapLeft = max(blockLeft, lastLeft)
        let overlapRight = min(blockRight, lastRight)
        let overlapWidth = max(0, overlapRight - overlapLeft)
        let overlapCenter = overlapWidth > 0 ? (overlapLeft + overlapRight) / 2 : currentOffset
        let ratio = block.width > 0 ? overlapWidth / block.width : 0
        
        return (ratio, overlapWidth, overlapCenter)
    }
    
    private func endGame() {
        phase = .gameOver
        timer?.invalidate()
        timer = nil
        
        gameData.updateHighScore(score)
        let blocksPlaced = max(0, towerBlocks.count - 1)
        let coinsEarned = blocksPlaced
        if coinsEarned > 0 {
            gameData.addCoins(coinsEarned)
        }
        gameData.recordGame(score: score, blocksPlaced: blocksPlaced)
        
        gameData.playNotificationHaptic(.error)
        gameData.playSound(.gameOver)
    }
}
