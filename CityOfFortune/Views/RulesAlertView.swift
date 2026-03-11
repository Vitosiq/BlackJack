import SwiftUI

struct RulesAlertView: View {
    @ObservedObject var appState: AppState
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    dismissAlert()
                }
            
            VStack(spacing: 20) {
                HStack {
                    Spacer()
                    Button(action: {
                        dismissAlert()
                    }) {
                        Image("close")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 40, height: 40)
                            .offset(x: 20, y: -20)
                    }
                }

                VStack(alignment: .leading) {
                    Text("Rules Blackjack")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.bottom, 30)
                    Text("Many players think the goal is simply to score as many points as possible without exceeding 21. In reality, the true objective is to beat the dealer.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                    Text("The game uses a single deck, which increases the player’s chances compared to multi-deck blackjack. After every round, the deck is fully reshuffled.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 10)
                    Text("Card Values \n2–10 — face value \nJ, Q, K — 10 points \nA — 1 or 11 (11 as long as the total is ≤ 21, \notherwise 1)")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 10)
                    Text("Push (Tie) \nIf the player and the dealer finish with the same total, it’s a push. The bet is returned, and no one wins or loses.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 10)
                }
                .offset(y:-20)
            }
            .padding(24)
            .background(Color.box)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.gray, lineWidth: 2)
            )
            .padding(.horizontal)
        }
        .transition(.opacity)
    }
    
    private func dismissAlert() {
        withAnimation {
            isPresented = false
        }
    }
}
