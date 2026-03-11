import SwiftUI

struct EarnView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var gameStateStore: GameStateStore
    @ObservedObject var settingsStore: SettingsStore
    @ObservedObject var appState: AppState
    @StateObject private var game = BlackjackGame()
    @State private var showResult = false
    @State private var showBalanceAlert = false
    @State private var showMenu = false
    @State private var showRulesAlert = false
    @State private var showLeaveGameAlert = false
    @State private var menuButtonY: CGFloat = 0
    @State private var menuButtonX: CGFloat = 0
    let onBuyCoins: (() -> Void)?
    
    init(gameStateStore: GameStateStore, settingsStore: SettingsStore, appState: AppState, onBuyCoins: (() -> Void)? = nil) {
        self.gameStateStore = gameStateStore
        self.settingsStore = settingsStore
        self.appState = appState
        self.onBuyCoins = onBuyCoins
    }
    
    var body: some View {
        ZStack {
            Image("gameBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            showMenu.toggle()
                        }
                    }) {
                        Image(showMenu ? "closeM" : "menu")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 40, height: 40)
                    }
                    .background(
                        GeometryReader { geometry in
                            Color.clear.preference(
                                key: MenuButtonPositionPreference.self,
                                value: geometry.frame(in: .global)
                            )
                        }
                    )
                    .onPreferenceChange(MenuButtonPositionPreference.self) { frame in
                        menuButtonY = frame.maxY
                        menuButtonX = frame.midX
                    }
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 50)
                .padding(.leading, 20)
                
                if game.gameState == .betting {
                    BetSelectionView(
                        game: game,
                        gameStateStore: gameStateStore,
                        onStartGame: {
                            game.startGame()
                            if game.gameState == .finished {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    processGameResult()
                                }
                            }
                        },
                        onInsufficientBalance: { showBalanceAlert = true }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if game.gameState == .dealing || game.gameState == .playerTurn || game.gameState == .dealerTurn {
                    BlackjackGameView(game: game, gameStateStore: gameStateStore) {
                        processGameResult()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if game.gameState == .finished && !showResult {
                    BlackjackGameView(game: game, gameStateStore: gameStateStore) {
                        processGameResult()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            if showResult {
                BlackjackResultView(game: game, gameStateStore: gameStateStore) {
                    handleResultDismiss()
                }
            }
            
            if appState.showGameplayAlert {
                GameplayAlertVIew(appState: appState, isPresented: $appState.showGameplayAlert)
                    .zIndex(1000)
            }
            
            if showBalanceAlert {
                NoCoinsAlertView(
                    isPresented: $showBalanceAlert,
                    onCancel: {
                    },
                    onBuyCoins: {
                        dismiss()
                        onBuyCoins?()
                    }
                )
                .zIndex(1001)
            }
            
            if showMenu && menuButtonY > 0 {
                EarnMenuView(
                    isSoundOn: Binding(
                        get: { settingsStore.settings.musicEnabled },
                        set: { settingsStore.updateMusic($0) }
                    ),
                    onClose: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            showMenu = false
                        }
                    },
                    onShowRules: {
                        showRulesAlert = true
                        showMenu = false
                    },
                    onDismiss: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            showMenu = false
                            showLeaveGameAlert = true
                        }
                    }
                )
                .frame(width: 90)
                .position(x: menuButtonX, y: menuButtonY + 60)
                .zIndex(1002)
            }
            
            if showRulesAlert {
                RulesAlertView(appState: appState, isPresented: $showRulesAlert)
                    .zIndex(1003)
            }

            if showLeaveGameAlert {
                LeaveGameAlert(
                    isPresented: $showLeaveGameAlert,
                    onLeave: { dismiss() }
                )
                .zIndex(1004)
            }
        }
        .onAppear {
            checkBalance()
        }
        .onChange(of: game.gameState) { newState in
            if newState == .betting {
                checkBalance()
            }
            
            if newState == .finished && game.result != nil && !showResult {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    processGameResult()
                }
            }
        }
        .onChange(of: gameStateStore.gameState.balance) { _ in
            if game.gameState == .betting {
                checkBalance()
            }
        }
    }
    
    private func checkBalance() {
        let hasNoBalance = gameStateStore.gameState.balance == 0
        let hasBetPlaced = game.bet > 0
        if hasNoBalance && game.gameState == .betting && !hasBetPlaced {
            showBalanceAlert = true
        }
    }
    
    private func processGameResult() {
        guard let result = game.result else { return }
        
        switch result {
        case .playerWin, .playerBlackjack:
            gameStateStore.gameState.balance += game.bet * 2
        case .draw:
            gameStateStore.gameState.balance += game.bet
        case .dealerWin, .playerBust:
            break
        }
        
        showResult = true
    }
    
    private func handleResultDismiss() {
        showResult = false
        game.reset()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            checkBalance()
        }
    }
}
