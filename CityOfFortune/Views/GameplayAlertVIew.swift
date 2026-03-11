import SwiftUI

struct GameplayAlertVIew: View {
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
                    Text("Welcome")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.bottom, 30)
                    Text("Welcome to the world of 21! Here, every hand is a chance to grow your earnings.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                    Text("Place your bets, double your winnings, and use your profit to upgrade your city.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 10)
                    Text("The stronger your city becomes, the higher you climb in the leaderboard — compete with other cities and fight for the top spot!")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 10)
                    Text("Ready to play smart, earn big, and build the most powerful city? Let’s begin!")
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

