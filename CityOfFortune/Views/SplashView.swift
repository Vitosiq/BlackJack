import SwiftUI

struct SplashView: View {
    @ObservedObject var appState: AppState
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            Image("splashBack")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack {
                Spacer()
                
                Rectangle()
                    .foregroundStyle(Color.red)
                    .frame(width: 120, height: 120)
                    .cornerRadius(30)
                
                Spacer()
                HStack {
                    Image("spinner")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .rotationEffect(.degrees(rotation))
                        .rotationEffect(.degrees(rotation))
                        .onAppear {
                            withAnimation(
                                .linear(duration: 1.5)
                                    .repeatForever(autoreverses: false)
                            ) {
                                rotation = 360
                            }
                        }
                    Text("Loading...")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }
                .padding(.bottom, 100)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                appState.completeSplash()
            }
        }
    }
}

