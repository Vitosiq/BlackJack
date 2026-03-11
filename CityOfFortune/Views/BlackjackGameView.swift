import SwiftUI

struct BlackjackGameView: View {
    @ObservedObject var game: BlackjackGame
    @ObservedObject var gameStateStore: GameStateStore
    let onGameEnd: () -> Void
    
    var body: some View {
        VStack() {
            Spacer()
            VStack(spacing: 15) {
                HStack(spacing: -35) {
                    ForEach(Array(game.dealerHand.cards.enumerated()), id: \.element.id) { index, card in
                        if index == 0 && (game.gameState == .playerTurn || game.gameState == .dealing) {
                            Image("backCard")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 120, height: 180)
                                .zIndex(Double(index))
                        } else {
                            Image(card.imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 120, height: 180)
                                .zIndex(Double(index))
                        }
                    }
                }
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, alignment: .center)
                
                Text("\(game.dealerHand.value)")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
                    .padding(10)
                    .padding(.horizontal, 20)
                    .background(Color.alert)
                    .cornerRadius(20)
                
            }
            
            Spacer()
            if game.gameState == .playerTurn {
                let canDoubleBet = game.canDouble && game.bet <= gameStateStore.gameState.balance
                
                HStack(spacing: 15) {
                    
                    if canDoubleBet {
                        Button(action: {
                            if let additionalBet = game.doubleDown() {
                                gameStateStore.gameState.balance -= additionalBet
                            }
                        }) {
                            VStack {
                                Image("double")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 60, height: 60)
                                Text("Double")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    
                    Button(action: {
                        game.hit()
                    }) {
                        VStack {
                            Image("hit")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 60, height: 60)
                            Text("Hit")
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                        }
                    }

                    
                    Button(action: {
                        game.stand()
                    }) {
                        VStack {
                            Image("stand")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 60, height: 60)
                            Text("Stand")
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            
            if game.gameState == .dealerTurn {
                Text("Dealer is playing...")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
            }
            
            if game.gameState == .finished {
                Text("Game Over")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
            }
            Spacer()
            VStack(spacing: 15) {
                
                Text("\(game.playerHand.value)")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
                    .padding(10)
                    .padding(.horizontal, 20)
                    .background(Color.alert)
                    .cornerRadius(20)
                HStack(spacing: -35) {
                    ForEach(Array(game.playerHand.cards.enumerated()), id: \.element.id) { index, card in
                        Image(card.imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 180)
                            .zIndex(Double(index))
                    }
                }
                .padding(.horizontal, 20)
            }
            Spacer()
            HStack {
                Spacer()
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
                .padding(15)
                .padding(.horizontal, 20)
                .background(Color.box)
                .cornerRadius(12)
                
                Spacer()
                
                VStack {
                    Text("Bet:")
                        .font(.system(size: 14)).bold()
                        .foregroundColor(.gray)
                    HStack {
                        Image("coin")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                        Text("\(game.bet)")
                            .font(.system(size: 16)).bold()
                            .foregroundColor(.white)
                    }
                }
                .padding(15)
                .padding(.horizontal, 20)
                .background(Color.alert)
                .cornerRadius(12)
                
                Spacer()
            }
            .padding(.bottom, 20)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
