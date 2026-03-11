import SwiftUI

struct BetSelectionView: View {
    @ObservedObject var game: BlackjackGame
    @ObservedObject var gameStateStore: GameStateStore
    let onStartGame: () -> Void
    var onInsufficientBalance: (() -> Void)? = nil
    
    private let betOptions: [(amount: Int, imageName: String)] = [
        (1, "coin1"),
        (5, "coin5"),
        (25, "coin25"),
        (50, "coin50"),
        (100, "coin100"),
        (500, "coin500"),
        (1000, "coin1000")
    ]
    
    var canStartGame: Bool {
        game.bet > 0
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                
                Spacer()
                
                HStack {
                    Spacer()
                    Image("deck")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 150, height: 150)
                }.padding(.trailing, 5)
                
                Spacer()
                
                Button(action: {
                    if canStartGame {
                        onStartGame()
                    }
                }) {
                    if canStartGame {
                        Image("deal")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180, height: 160)
                    } else {
                        Rectangle()
                            .foregroundStyle(Color.clear)
                            .frame(width: 180, height: 160)
                    }
                }
                .disabled(!canStartGame)
                Spacer()
                
                HStack {
                    VStack {
                        Button(action: {
                            if game.bet > 0 {

                                gameStateStore.gameState.balance += game.bet
                                game.clearBet()
                            } else {

                                let allInAmount = gameStateStore.gameState.balance
                                game.setAllInBet(allInAmount)
                                gameStateStore.gameState.balance -= allInAmount
                            }
                        }) {
                            Text(game.bet > 0 ? "Clear Bet" : "All In")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.red)
                                .frame(width: 120, height: 40)
                                .background(game.bet > 0 ? Color.white : Color.white)
                                .cornerRadius(12)
                        }
                        
                        VStack {
                            Text("Bank:")
                                .font(.system(size: 14)).bold()
                                .foregroundColor(.gray)
                            HStack {
                                Image("coin")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 20, height: 20)
                                Text("\(gameStateStore.gameState.balance)")
                                    .font(.system(size: 16)).bold()
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(10)
                        .padding(.horizontal, 20)
                        .background(Color.box)
                        .cornerRadius(20)
                    }
                    Spacer()
                    VStack(spacing: 10) {
                        
                        if game.bet > 0, let lastCoin = game.betCoins.last {
                            Button(action: {
                                if let removedAmount = game.removeLastBet() {
                                    gameStateStore.gameState.balance += removedAmount
                                }
                            }) {
                                ZStack {
                                    
                                    if let coinImageName = getCoinImageName(for: lastCoin) {
                                        Image(coinImageName)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 70, height: 70)
                                    } else {
                                        Text("\(lastCoin)")
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundColor(.yellow)
                                    }
                                }
                            }
                        } else {
                            ZStack {
                                Image("betPlace")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 70, height: 70)
                            }
                        }
                        
                        if game.bet >= 0 {
                            Text("\(game.bet)")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.trailing, 20)

                }
                .padding(.horizontal, 40)
                
                VStack {
                    HStack(spacing: 15) {
                        ForEach(Array(betOptions.prefix(4)), id: \.amount) { option in
                            coinButton(for: option)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    HStack(spacing: 15) {
                        ForEach(Array(betOptions.suffix(3)), id: \.amount) { option in
                            coinButton(for: option)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(10)
                .background(Color.box)
                .cornerRadius(20)
                .padding(.horizontal)
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func coinButton(for option: (amount: Int, imageName: String)) -> some View {
        let canAddBet = option.amount <= gameStateStore.gameState.balance

        return Button(action: {
            if canAddBet {
                game.addToBet(option.amount)
                gameStateStore.gameState.balance -= option.amount
            } else {
                onInsufficientBalance?()
            }
        }) {
            VStack(spacing: 8) {
                Image(option.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 70, height: 70)
                    .opacity(canAddBet ? 1.0 : 0.5)
            }
        }
    }
    
    private func getCoinImageName(for amount: Int) -> String? {
        return betOptions.first(where: { $0.amount == amount })?.imageName
    }
}
