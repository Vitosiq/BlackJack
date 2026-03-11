import SwiftUI

struct BlackjackResultView: View {
    @ObservedObject var game: BlackjackGame
    @ObservedObject var gameStateStore: GameStateStore
    let onDismiss: () -> Void
    
    var winnings: Int {
        guard let result = game.result else { return 0 }
        switch result {
        case .playerWin, .playerBlackjack:
            return game.bet * 2
        case .draw:
            return game.bet
        case .dealerWin, .playerBust:
            return 0
        }
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                if let imageName = game.getResultImageName() {
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 300)
                }
                
                if winnings > 0 {
                    VStack(spacing: 10) {
                        Text("You won!")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("+\(winnings) coins")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.yellow)
                    }
                } else if game.result == .draw {
                    VStack(spacing: 10) {
                        Text("Draw")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Bet returned: \(game.bet) coins")
                            .font(.system(size: 18))
                            .foregroundColor(.white.opacity(0.8))
                    }
                } else {
                    VStack(spacing: 10) {
                        Text("You lost")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("-\(game.bet) coins")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.red)
                    }
                }
                
                Button(action: {
                    onDismiss()
                }) {
                    Text("Continue")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(Color.green)
                        .cornerRadius(12)
                }
                .padding(.top, 20)
            }
            .padding(40)
        }
    }
}
