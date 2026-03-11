import SwiftUI

struct BalanceAlertView: View {
    @Binding var isPresented: Bool
    let requiredBalance: Int
    let balance: Int
    let onPlayEarn: (() -> Void)?
    let onBuyCoins: (() -> Void)?
    
    private var difference: Int {
        max(0, requiredBalance - balance)
    }
    
    init(isPresented: Binding<Bool>, requiredBalance: Int, balance: Int, onPlayEarn: (() -> Void)? = nil, onBuyCoins: (() -> Void)? = nil) {
        self._isPresented = isPresented
        self.requiredBalance = requiredBalance
        self.balance = balance
        self.onPlayEarn = onPlayEarn
        self.onBuyCoins = onBuyCoins
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isPresented = false
                    }
                }
            
            VStack(spacing: 0) {
                Text("Need more coins!")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 24)
                    .padding(.bottom, 16)
                
                Text("You're short of \(difference) coins. Play a quick game or get a boost in the shop.")
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                
                VStack(spacing: 0) {
                    Divider()
                        .background(Color.gray.opacity(0.3))
                    
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            isPresented = false
                        }
                        onPlayEarn?()
                    }) {
                        Text("Play & Earn")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                    }
                    
                    Divider()
                        .background(Color.gray.opacity(0.3))
                    
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            isPresented = false
                        }
                        onBuyCoins?()
                    }) {
                        Text("Buy Coins")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                    }
                    
                    Divider()
                        .background(Color.gray.opacity(0.3))
                    
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            isPresented = false
                        }
                    }) {
                        Text("Cancel")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                    }
                }
                .padding(.bottom, 8)
            }
            .background(Color.alert)
            .cornerRadius(20)
            .padding(.horizontal, 40)
        }
        .transition(.opacity.combined(with: .scale))
    }
}
