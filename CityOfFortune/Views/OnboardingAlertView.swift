import SwiftUI

struct OnboardingAlertView: View {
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
                    Text("How to Play?")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.bottom, 30)
                    Text("Your goal is to build and grow your own casino city. Upgrade your buildings, unlock new ones, and increase your city’s popularity.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                    Text("Earn popularity points to climb the global leaderboard and compete with other players for the top spot.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 10)
                    Text("You earn coins by playing Blackjack 21. Win a round — and your bet is paid x2, helping you progress faster, upgrade buildings, and expand your city.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 10)
                    Text("Build smarter, play better, and make your city the most popular in the world.")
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

