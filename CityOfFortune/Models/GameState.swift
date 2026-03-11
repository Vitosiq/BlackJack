import Foundation

struct GameState: Codable {
    var balance: Int
    var cityName: String
    var rating: Int
    var lastBonusDate: Date?
    var firstLaunchDate: Date?
    var lastFreeCoinDate: Date?
    var currentStage: Int
    var upgradedStages: Set<Int>
    
    static var `default`: GameState {
        GameState(
            balance: 1000,
            cityName: generateRandomCityName(),
            rating: 0,
            lastBonusDate: nil,
            firstLaunchDate: nil,
            lastFreeCoinDate: nil,
            currentStage: 0,
            upgradedStages: []
        )
    }
    
    private static func generateRandomCityName() -> String {
        let randomDigits = String(format: "%04d", Int.random(in: 0...9999))
        return "City#\(randomDigits)"
    }
}

@MainActor
class GameStateStore: ObservableObject {
    @Published var gameState: GameState = .default {
        didSet {
            save()
        }
    }
    
    private let key = "savedGameState"
    
    init() {
        load()
    }
    
    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let encoded = try? encoder.encode(gameState) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }
    
    private func load() {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? decoder.decode(GameState.self, from: data) {
            gameState = decoded
            if gameState.currentStage == 0 && gameState.upgradedStages.isEmpty {
            }
        } else {
            gameState = .default
            gameState.firstLaunchDate = Date()
            save()
        }
    }
    
    func updateBalance(_ newBalance: Int) {
        gameState.balance = newBalance
    }
    
    func updateCityName(_ newCityName: String) {
        gameState.cityName = newCityName
    }
    
    func updateRating(_ newRating: Int) {
        gameState.rating = newRating
    }
    
    func shouldShowDailyBonus() -> Bool {
        let calendar = Calendar.current
        let today = Date()
        
        guard let lastDate = gameState.lastBonusDate else {
            return true
        }
        
        let isDifferentDay = !calendar.isDate(lastDate, inSameDayAs: today)
        return isDifferentDay
    }
    
    func forceShowDailyBonus() {
        gameState.lastBonusDate = Calendar.current.date(byAdding: .day, value: -1, to: Date())
        save()
    }
    
    func claimDailyBonus(bonusAmount: Int) {
        gameState.balance += bonusAmount
        gameState.lastBonusDate = Date()
    }
    
    func clearAllData() {
        gameState = .default
        UserDefaults.standard.removeObject(forKey: key)
    }
    
    func canClaimFreeCoins() -> Bool {
        guard let lastDate = gameState.lastFreeCoinDate else {
            return true
        }
        
        let now = Date()
        let timeElapsed = now.timeIntervalSince(lastDate)
        let oneHourInSeconds: TimeInterval = 3600
        
        return timeElapsed >= oneHourInSeconds
    }
    
    func getFreeCoinCooldownRemaining() -> TimeInterval {
        guard let lastDate = gameState.lastFreeCoinDate else {
            return 0
        }
        
        let now = Date()
        let timeElapsed = now.timeIntervalSince(lastDate)
        let oneHourInSeconds: TimeInterval = 3600
        
        if timeElapsed >= oneHourInSeconds {
            return 0
        }
        
        return oneHourInSeconds - timeElapsed
    }
    
    func claimFreeCoins() {
        guard canClaimFreeCoins() else { return }
        
        gameState.balance += 50
        gameState.lastFreeCoinDate = Date()
    }
    
    func purchaseCoins(amount: Int) {
        gameState.balance += amount
    }
    
    struct StageUpgrade {
        let stage: Int
        let price: Int
        let rating: Int
    }
    
    private let stageUpgrades: [StageUpgrade] = [
        StageUpgrade(stage: 1, price: 1000, rating: 20),
        StageUpgrade(stage: 2, price: 2000, rating: 30),
        StageUpgrade(stage: 3, price: 3000, rating: 40),
        StageUpgrade(stage: 4, price: 4000, rating: 50),
        StageUpgrade(stage: 5, price: 5000, rating: 60),
        StageUpgrade(stage: 6, price: 6000, rating: 80),
        StageUpgrade(stage: 7, price: 4000, rating: 35),
        StageUpgrade(stage: 8, price: 7000, rating: 90),
        StageUpgrade(stage: 9, price: 8000, rating: 100),
        StageUpgrade(stage: 10, price: 8000, rating: 120)
    ]
    
    func getCurrentStage() -> Int {
        return gameState.currentStage
    }
    
    func getMaxStage() -> Int {
        return 10
    }
    
    func isStageUpgraded(_ stage: Int) -> Bool {
        return gameState.upgradedStages.contains(stage)
    }
    
    func canUpgradeStage(_ stage: Int) -> Bool {
        guard stage >= 1 && stage <= 10 else { return false }
        return !gameState.upgradedStages.contains(stage) && gameState.currentStage == stage - 1
    }
    
    func getUpgradePrice(for stage: Int) -> Int? {
        return stageUpgrades.first(where: { $0.stage == stage })?.price
    }
    
    func getUpgradeRating(for stage: Int) -> Int? {
        return stageUpgrades.first(where: { $0.stage == stage })?.rating
    }
    
    func upgradeStage(_ stage: Int) -> Bool {
        guard let price = getUpgradePrice(for: stage),
              let rating = getUpgradeRating(for: stage),
              canUpgradeStage(stage),
              gameState.balance >= price else {
            return false
        }
        
        gameState.balance -= price
        gameState.rating += rating
        gameState.upgradedStages.insert(stage)
        gameState.currentStage = max(gameState.currentStage, stage)
        
        return true
    }
}
