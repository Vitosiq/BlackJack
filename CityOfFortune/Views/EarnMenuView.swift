import SwiftUI

struct EarnMenuView: View {
    @Binding var isSoundOn: Bool
    let onClose: () -> Void
    let onShowRules: () -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            Color.clear
                .ignoresSafeArea()
                .onTapGesture {
                    onClose()
                }
            VStack(spacing: 25) {
                Button(action: {
                    isSoundOn.toggle()
                }) {
                    Image(isSoundOn ? "soundOn" : "soundOff")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
                
                Button(action: {
                    onShowRules()
                }) {
                    Image("rules")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
                
                Button(action: {
                    onDismiss()
                }) {
                    Image("exit")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 10)
            .background(Color(.box))
            .cornerRadius(30)
            .padding(.top, 30)
        }
        .transition(.opacity)
    }
}
