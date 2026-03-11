import Foundation

enum Suit: String, CaseIterable {
    case spades, diamonds, clubs, hearts
}

enum Rank: Int, CaseIterable {
    case ace = 1, two, three, four, five, six, seven, eight, nine, ten, jack, queen, king
    
    var value: Int {
        switch self {
        case .ace: return 11
        case .jack, .queen, .king: return 10
        default: return rawValue
        }
    }
    
    var imageName: String {
        let suitPrefix: String
        switch self {
        case .ace: return "ace"
        case .jack: return "Jack"
        case .queen: return "Queen"
        case .king: return "King"
        default: return "\(rawValue)"
        }
    }
}

struct Card: Identifiable {
    let id = UUID()
    let suit: Suit
    let rank: Rank
    
    var imageName: String {
        let suitName = suit.rawValue
        let rankName: String
        switch rank {
        case .ace: rankName = "Ace"
        case .jack: rankName = "Jack"
        case .queen: rankName = "Queen"
        case .king: rankName = "King"
        default: rankName = "\(rank.rawValue)"
        }
        return "\(suitName)\(rankName)"
    }
    
    var value: Int {
        rank.value
    }
}

struct Hand {
    var cards: [Card] = []
    
    var value: Int {
        var total = 0
        var aceCount = 0
        
        for card in cards {
            if card.rank == .ace {
                aceCount += 1
                total += 11
            } else {
                total += card.value
            }
        }
        
        while total > 21 && aceCount > 0 {
            total -= 10
            aceCount -= 1
        }
        
        return total
    }
    
    var isBlackjack: Bool {
        cards.count == 2 && value == 21
    }
    
    var isBust: Bool {
        value > 21
    }
}

@MainActor
class BlackjackGame: ObservableObject {
    @Published var deck: [Card] = []
    @Published var playerHand: Hand = Hand()
    @Published var dealerHand: Hand = Hand()
    @Published var bet: Int = 0
    @Published var betCoins: [Int] = []
    @Published var gameState: GameState = .betting
    @Published var result: GameResult?
    
    enum GameState {
        case betting
        case dealing
        case playerTurn
        case dealerTurn
        case finished
    }
    
    enum GameResult {
        case playerWin
        case dealerWin
        case draw
        case playerBust
        case playerBlackjack
    }
    
    init() {
        createDeck()
    }
    
    func createDeck() {
        deck = []
        for suit in Suit.allCases {
            for rank in Rank.allCases {
                deck.append(Card(suit: suit, rank: rank))
            }
        }
        deck.shuffle()
    }
    
    func setBet(_ amount: Int) {
        bet = amount
    }
    
    func addToBet(_ amount: Int) {
        bet += amount
        betCoins.append(amount)
    }
    
    func removeLastBet() -> Int? {
        guard let lastCoin = betCoins.last else { return nil }
        bet -= lastCoin
        betCoins.removeLast()
        return lastCoin
    }
    
    func clearBet() {
        bet = 0
        betCoins.removeAll()
    }
    
    func setAllInBet(_ maxBalance: Int) {
        bet = maxBalance
        betCoins.removeAll()
        betCoins.append(maxBalance)
    }
    
    func startGame() {
        guard bet > 0 else { return }
        createDeck()
        playerHand = Hand()
        dealerHand = Hand()
        result = nil
        gameState = .dealing
        dealInitialCards()
    }
    
    private func dealInitialCards() {
        playerHand.cards.append(deck.removeFirst())
        playerHand.cards.append(deck.removeFirst())
        
        dealerHand.cards.append(deck.removeFirst())
        dealerHand.cards.append(deck.removeFirst())
        
        if playerHand.isBlackjack {
            gameState = .finished
            result = .playerBlackjack
        } else {
            gameState = .playerTurn
        }
    }
    
    func hit() {
        guard gameState == .playerTurn else { return }
        
        playerHand.cards.append(deck.removeFirst())
        
        if playerHand.isBust {
            gameState = .finished
            result = .playerBust
        }
    }
    
    func stand() {
        guard gameState == .playerTurn else { return }
        
        gameState = .dealerTurn
        playDealer()
    }
    
    var canDouble: Bool {

        return gameState == .playerTurn && playerHand.cards.count == 2
    }
    
    func doubleDown() -> Int? {
        guard canDouble else { return nil }
        
        let additionalBet = bet
        bet += additionalBet
        
        playerHand.cards.append(deck.removeFirst())
        
        if playerHand.isBust {
            gameState = .finished
            result = .playerBust
        } else {
            gameState = .dealerTurn
            playDealer()
        }
        
        return additionalBet
    }
    
    private func playDealer() {
        while dealerHand.value < 17 {
            dealerHand.cards.append(deck.removeFirst())
        }
        
        gameState = .finished
        determineWinner()
    }
    
    private func determineWinner() {
        if dealerHand.isBust {
            result = .playerWin
        } else if playerHand.value > dealerHand.value {
            result = .playerWin
        } else if dealerHand.value > playerHand.value {
            result = .dealerWin
        } else {
            result = .draw
        }
    }
    
    func reset() {
        bet = 0
        betCoins.removeAll()
        playerHand = Hand()
        dealerHand = Hand()
        gameState = .betting
        result = nil
        createDeck()
    }
    
    func getResultImageName() -> String? {
        guard let result = result else { return nil }
        switch result {
        case .playerWin: return "win"
        case .dealerWin: return "dealerWin"
        case .draw: return "draw"
        case .playerBust: return "bust"
        case .playerBlackjack: return "blackjack"
        }
    }
}
