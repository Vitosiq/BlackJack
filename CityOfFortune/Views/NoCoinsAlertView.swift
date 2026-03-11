import SwiftUI

struct NoCoinsAlertView: View {
    @Binding var isPresented: Bool
    let onCancel: () -> Void
    let onBuyCoins: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isPresented = false
                        onCancel()
                    }
                }
            
            VStack(spacing: 0) {
                Text("Need more coins!")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 24)
                    .padding(.bottom, 16)
                
                Text("You don't have any coins. Get a boost in the shop to continue playing.")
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
                            onBuyCoins()
                        }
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
