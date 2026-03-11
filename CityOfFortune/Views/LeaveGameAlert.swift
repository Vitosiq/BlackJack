import SwiftUI

struct LeaveGameAlert: View {
    @Binding var isPresented: Bool
    var onLeave: () -> Void = {}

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
                Text("Leave the game?")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 24)
                    .padding(.bottom, 16)

                Text("If you exit now, your bet will be lost.")
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)

                Divider()
                    .background(Color.gray.opacity(0.3))

                HStack(spacing: 0) {
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            isPresented = false
                        }
                    }) {
                        Text("Stay")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                    }

                    Divider()
                        .background(Color.gray.opacity(0.3))
                        .frame(height: 50)

                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            isPresented = false
                            onLeave()
                        }
                    }) {
                        Text("Leave")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.red)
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
