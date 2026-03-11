import SwiftUI

struct UpgradeFrameView: View {
    let currentStage: Int
    let stage: Int
    let price: Int
    let rating: Int
    let onUpgrade: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    onCancel()
                }
            
            VStack {
                Spacer()
                
                VStack(spacing: 20) {
                    HStack {
                        Spacer()
                        Button(action: {
                            onCancel()
                        }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 24))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 40)
                    .padding(.top, 20)
                    Image("bulging\(stage)u")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 300, height: 220)
                    
                    HStack {
                        Text("Upgrade Benefits")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.horizontal, 40)
                    
                    HStack {
                        Text("Building Lvl:")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                        Spacer()
                        HStack(spacing: 0) {
                            Text("\(currentStage)lvl")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                            Text("\(stage)lvl")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 40)
                    HStack {
                        Text("Popularity:")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                        Spacer()
                        HStack {
                            HStack() {
                                Text("+\(rating)")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                                Image("person")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 20, height: 20)
                            }
                        }
                    }
                    .padding(.horizontal, 40)
                    
                    Button(action: onUpgrade) {
                        HStack(spacing: 8) {
                            Image("coin")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20, height: 20)
                            Text("Upgrade \(price)")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.red)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 80)
                }
                .background(Color.box)
                .cornerRadius(20, corners: [.topLeft, .topRight])
                .frame(maxWidth: .infinity)
            }
        }
        .transition(.move(edge: .bottom))
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
