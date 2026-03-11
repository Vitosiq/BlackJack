import SwiftUI

struct MainView: View {
    @ObservedObject var appState: AppState
    @ObservedObject var gameStateStore: GameStateStore
    @ObservedObject var gameCenterService: GameCenterService
    @ObservedObject var settingsStore: SettingsStore
    var rewardedAdService: RewardedAdServiceProtocol
    var musicService: MusicPlayerServiceProtocol
    @StateObject private var inAppPurchaseService: InAppPurchaseService
    @State private var selectedTab: Int = 0
    @State private var showRatingAlert = false
    @State private var showShopAlert = false
    @State private var showEarnView = false
    @State private var showDailyBonus = false
    @State private var showSettings = false
    @State private var showNotificationImage = false
    @State private var notificationImageName: String = ""
    @State private var previousBalance: Int = 0
    @State private var previousCityName: String = ""
    @State private var previousStage: Int = 0
    @State private var showUpgradeFrame = false
    @State private var selectedUpgradeStage: Int = 0
    @State private var showInsufficientBalance = false
    @State private var requiredBalance: Int = 0

    init(appState: AppState, gameStateStore: GameStateStore, gameCenterService: GameCenterService, rewardedAdService: RewardedAdServiceProtocol, settingsStore: SettingsStore, musicService: MusicPlayerServiceProtocol) {
        self._appState = ObservedObject(wrappedValue: appState)
        self._gameStateStore = ObservedObject(wrappedValue: gameStateStore)
        self._gameCenterService = ObservedObject(wrappedValue: gameCenterService)
        self._settingsStore = ObservedObject(wrappedValue: settingsStore)
        self.rewardedAdService = rewardedAdService
        self.musicService = musicService
        self._inAppPurchaseService = StateObject(wrappedValue: InAppPurchaseService(grantHandler: { _, coins in
            gameStateStore.purchaseCoins(amount: coins)
        }))
    }

    var body: some View {
        ZStack {
            Image("mainBack")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 30) {
                        ForEach(1...10, id: \.self) { index in
                            ZStack {
                                let imageName = (index == 1 || !gameStateStore.isStageUpgraded(index)) 
                                    ? "bulging\(index)" 
                                    : "bulging\(index)u"
                                Image(imageName)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 300, height: 220)
                                    .padding(.horizontal)
                                
                                if index == gameStateStore.getCurrentStage() {
                                    VStack {
                                        HStack {
                                            Text("lvl. \(index)")
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(Color.box.opacity(0.9))
                                                .cornerRadius(12)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 12)
                                                        .stroke(Color.gray, lineWidth: 1)
                                                )
                                            Spacer()
                                        }
                                        Spacer()
                                    }
                                    .frame(width: 300, height: 220)
                                    .padding(.horizontal)
                                }
                                
                                if gameStateStore.canUpgradeStage(index) {
                                    VStack {
                                        Spacer()
                                        Button(action: {
                                            selectedUpgradeStage = index
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                showUpgradeFrame = true
                                            }
                                        }) {
                                            if let price = gameStateStore.getUpgradePrice(for: index) {
                                                Text("Upgrade")
                                                    .font(.system(size: 14, weight: .bold))
                                                    .foregroundColor(.white)
                                                    .frame(width: 130, height: 50)
                                                    .background(Color.red)
                                                    .cornerRadius(12)

                                            }
                                        }
                                        .padding(.bottom, 10)
                                    }
                                    .frame(width: 300, height: 220)
                                }
                            }
                        }
                    }
                    .padding(.top, 70)
                    .padding(.vertical)
                    .frame(maxWidth: .infinity)
                }
            }.padding(.top, 100)
            
            VStack(spacing: 0) {
                ZStack {
                    Image("head")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 120)
                        .ignoresSafeArea(edges: .top)
                    HStack {
                        HStack {
                            Image("coin")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20, height: 20)
                            Text("\(gameStateStore.gameState.balance)")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        ZStack {
                            Image("center")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 135, height: 50)
                            VStack {
                                Text(gameStateStore.gameState.cityName)
                                    .font(.system(size: 12))
                                    .foregroundColor(.red)
                                Text("Stage \(gameStateStore.getCurrentStage())/\(gameStateStore.getMaxStage())")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white)
                            }
                        }
                        
                        HStack {
                            Image("person")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20, height: 20)
                            Text("\(gameStateStore.gameState.rating)")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    }.padding(.horizontal, 40)
                    HStack(spacing: 12) {
                        Button(action: {
                            showEarnView = true
                        }) {
                            HStack {
                                Image("earn")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 18, height: 18)
                                Text("Earn")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.black)
                            }
                            .frame(width: 110, height: 40)
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                showRatingAlert = true
                            }
                        }) {
                            HStack {
                                Image("rating")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 18, height: 18)
                                Text("Rating")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.black)
                            }
                            .frame(width: 110, height: 40)
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                showShopAlert = true
                            }
                        }) {
                            HStack {
                                Image("shop")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 18, height: 18)
                                Text("Shop")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.black)
                            }
                            .frame(width: 110, height: 40)
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                    }
                    .padding(.top, 130)
                }
                if showNotificationImage {
                    Button(action: {
                        dismissNotification()
                    }) {
                        Image(notificationImageName)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                    }
                    .padding(.horizontal)
                    .transition(.opacity.combined(with: .scale))
                    .padding(.top, 10)
                }

                Spacer()
                VStack(spacing: 12) {
                    
                    HStack {
                        Spacer()
                        VStack(spacing: 10) {
                            if gameStateStore.shouldShowDailyBonus() {
                                Button(action: {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        showDailyBonus = true
                                    }
                                }) {
                                    Image("bonus")
                                        .resizable()
                                        .frame(width: 40, height: 40)
                                }
                            }
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    showSettings = true
                                }
                            }) {
                                Image("settings")
                                    .resizable()
                                    .frame(width: 40, height: 40)
                            }
                        }
                    }
                    .padding(.horizontal, 40)
                }
                .padding(.bottom, 70)
            }
            .ignoresSafeArea(edges: .top)
            
            if appState.showOnboardingAlert {
                OnboardingAlertView(
                    appState: appState,
                    isPresented: $appState.showOnboardingAlert
                )
                .zIndex(1000)
                .transition(.opacity.combined(with: .scale))
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: appState.showOnboardingAlert)
            }
            if showSettings {
                SettingsView(
                    isPresented: $showSettings,
                    gameStateStore: gameStateStore,
                    settingsStore: settingsStore,
                    appState: appState
                )
                .zIndex(1000)
                .transition(.opacity.combined(with: .scale))
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showSettings)
            }

            
            if showRatingAlert {
                RatingAlertView(
                    isPresented: $showRatingAlert,
                    gameStateStore: gameStateStore,
                    gameCenterService: gameCenterService
                )
                    .zIndex(1000)
                    .transition(.opacity.combined(with: .scale))
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showRatingAlert)
            }
            
            if showShopAlert {
                ShopAlertView(
                    isPresented: $showShopAlert,
                    gameStateStore: gameStateStore,
                    inAppPurchaseService: inAppPurchaseService,
                    rewardedAdService: rewardedAdService
                )
                .zIndex(1000)
                .transition(.opacity.combined(with: .scale))
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showShopAlert)
            }
            
            if showDailyBonus {
                DailyBonusView(gameStateStore: gameStateStore, isPresented: $showDailyBonus)
                    .zIndex(1001)
                    .transition(.opacity.combined(with: .scale))
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showDailyBonus)
            }
            
            if showUpgradeFrame, let price = gameStateStore.getUpgradePrice(for: selectedUpgradeStage),
               let rating = gameStateStore.getUpgradeRating(for: selectedUpgradeStage) {
                UpgradeFrameView(
                    currentStage: gameStateStore.getCurrentStage(),
                    stage: selectedUpgradeStage,
                    price: price,
                    rating: rating,
                    onUpgrade: {
                        let previousStage = gameStateStore.getCurrentStage()
                        let upgradePrice = price
                        
                        if gameStateStore.upgradeStage(selectedUpgradeStage) {
                            gameCenterService.submitScore(gameStateStore.gameState.rating) { _ in }
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                showUpgradeFrame = false
                            }
                            
                            if gameStateStore.getCurrentStage() > previousStage {
                                notificationImageName = "stageChange"
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    showNotificationImage = true
                                }
                            }
                        } else {
                            requiredBalance = upgradePrice
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                showUpgradeFrame = false
                                showInsufficientBalance = true
                            }
                        }
                    },
                    onCancel: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            showUpgradeFrame = false
                        }
                    }
                )
                .zIndex(1002)
                .transition(.move(edge: .bottom))
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showUpgradeFrame)
            }
            
            if showInsufficientBalance {
                BalanceAlertView(
                    isPresented: $showInsufficientBalance,
                    requiredBalance: requiredBalance,
                    balance: gameStateStore.gameState.balance,
                    onPlayEarn: {
                        showEarnView = true
                    },
                    onBuyCoins: {
                        showShopAlert = true
                    }
                )
                .zIndex(1003)
                .transition(.opacity.combined(with: .scale))
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showInsufficientBalance)
            }
        }
        .fullScreenCover(isPresented: $showEarnView) {
            NavigationView {
                EarnView(
                    gameStateStore: gameStateStore,
                    settingsStore: settingsStore,
                    appState: appState,
                    onBuyCoins: {
                        showShopAlert = true
                    }
                )
            }
        }
        .onAppear {
            updateMusicPlayback()
            previousBalance = gameStateStore.gameState.balance
            previousCityName = gameStateStore.gameState.cityName
            previousStage = gameStateStore.getCurrentStage()
            checkDailyBonus()
        }
        .onChange(of: settingsStore.settings.musicEnabled) { _ in
            updateMusicPlayback()
        }
        .onChange(of: gameStateStore.gameState.balance) { newBalance in
            if newBalance > previousBalance {
                notificationImageName = "balanceChanged"
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    showNotificationImage = true
                }
            }
            previousBalance = newBalance
        }
        .onChange(of: gameStateStore.gameState.cityName) { newCityName in
            if !previousCityName.isEmpty && newCityName != previousCityName {
                notificationImageName = "nameChanged"
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    showNotificationImage = true
                }
            }
            previousCityName = newCityName
        }
        .onChange(of: appState.showOnboardingAlert) { isShowing in
            if !isShowing {
                checkDailyBonus()
            }
        }
        .onChange(of: gameStateStore.gameState.currentStage) { newStage in
            if previousStage > 0 && newStage > previousStage {
                notificationImageName = "stageChange"
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    showNotificationImage = true
                }
            }
            previousStage = newStage
        }
        .task(id: showNotificationImage) {
            guard showNotificationImage else { return }
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if showNotificationImage {
                dismissNotification()
            }
        }
    }
    
    private func updateMusicPlayback() {
        if settingsStore.settings.musicEnabled {
            musicService.play()
        } else {
            musicService.stop()
        }
    }

    private func dismissNotification() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showNotificationImage = false
        }
    }
    
    private func checkDailyBonus() {
        guard !appState.showOnboardingAlert else {
            return
        }
        
        let shouldShow = gameStateStore.shouldShowDailyBonus()
        
        if shouldShow && !showDailyBonus {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                if !appState.showOnboardingAlert {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        showDailyBonus = true
                    }
                }
            }
        }
    }
}

