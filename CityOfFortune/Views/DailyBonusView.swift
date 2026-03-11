import SwiftUI


struct DailyBonusView: View {
    @ObservedObject var gameStateStore: GameStateStore
    @Binding var isPresented: Bool
    
    @State private var bonusAmounts: [Int] = []
    @State private var selectedIndex: Int? = nil
    @State private var hasSelectedPrize = false
    
    private let allBonusAmounts = [50, 50, 50, 100, 100, 100, 150, 150, 300]
    
    init(gameStateStore: GameStateStore, isPresented: Binding<Bool>) {
        self.gameStateStore = gameStateStore
        self._isPresented = isPresented
        _bonusAmounts = State(initialValue: allBonusAmounts.shuffled())
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    if !hasSelectedPrize {
                        dismissAlert()
                    }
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

                VStack(spacing: 16) {
                    Text("Daily Bonus")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.bottom, 10)
                    
                    
                    if bonusAmounts.count == 9 {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                            ForEach(0..<9, id: \.self) { index in
                                BonusCard(
                                    bonusAmount: bonusAmounts[index],
                                    isSelected: selectedIndex == index,
                                    isRevealed: hasSelectedPrize,
                                    onTap: {
                                        selectPrize(at: index)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                    } else {
                        ProgressView()
                            .frame(height: 200)
                    }
                    if !hasSelectedPrize {
                        Text("Pick a card to get your reward!")
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.top, 10)
                    } else {
                        Text("Come back tomorrow for another prize!")
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.top, 10)
                    }
                    
                }
                .offset(y: -20)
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
        .transition(.opacity.combined(with: .scale))
        .onAppear {
            bonusAmounts = allBonusAmounts.shuffled()
        }
    }
    
    private var selectedPrizeAmount: Int {
        guard let index = selectedIndex,
              index >= 0 && index < bonusAmounts.count else {
            return 0
        }
        return bonusAmounts[index]
    }
    
    private func selectPrize(at index: Int) {
        guard !hasSelectedPrize else { return }
        
        selectedIndex = index
        hasSelectedPrize = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            guard let selectedIndex = self.selectedIndex,
                  selectedIndex >= 0 && selectedIndex < self.bonusAmounts.count else { return }
            let amount = self.bonusAmounts[selectedIndex]
            self.gameStateStore.claimDailyBonus(bonusAmount: amount)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.dismissAlert()
            }
        }
    }
    
    private func dismissAlert() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            isPresented = false
        }
    }
}

struct BonusCard: View {
    let bonusAmount: Int
    let isSelected: Bool
    let isRevealed: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 120)
                
                if isRevealed {
                    VStack(spacing: 4) {
                        Image("coin")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                        Text("\(bonusAmount)")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(4)
                    .cornerRadius(8)
                }
            }
        }
        .disabled(isRevealed)
    }
    
    private var imageName: String {
        if !isRevealed {
            return "secret"
        } else if isSelected {
            return "opened"
        } else {
            return "dark"
        }
    }
}


