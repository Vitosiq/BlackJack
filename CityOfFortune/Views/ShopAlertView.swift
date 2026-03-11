import SwiftUI
import StoreKit

struct ShopAlertView: View {
    @Binding var isPresented: Bool
    @ObservedObject var gameStateStore: GameStateStore
    var inAppPurchaseService: InAppPurchaseServiceProtocol
    var rewardedAdService: RewardedAdServiceProtocol

    @State private var countdownSeconds: Int = 0
    @State private var timer: Timer?
    @State private var purchaseOptions: [PurchaseOption] = []
    @State private var isLoadingProducts = true
    @State private var purchaseError: String?
    @State private var showPurchaseError = false
    @State private var purchasingProductId: String?
    @State private var isLoadingRewardedAd = false
    @State private var showRewardedAdError = false
    @State private var rewardedAdErrorMessage: String?

    var canClaimFree: Bool {
        gameStateStore.canClaimFreeCoins()
    }

    var countdownText: String {
        let displaySeconds = countdownSeconds >= 3600 ? 3599 : max(0, countdownSeconds)
        let minutes = displaySeconds / 60
        let seconds = displaySeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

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

                VStack(alignment: .leading, spacing: 16) {
                    Text("Shop")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.bottom, 10)

                    HStack {
                        HStack(spacing: 10) {
                            Image("coin")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 30, height: 30)
                            Text("+ 50")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        }

                        Spacer()

                        if canClaimFree {
                            Button(action: {
                                requestFreeCoinsAfterAd()
                            }) {
                                HStack {
                                    if isLoadingRewardedAd {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                            .scaleEffect(0.8)
                                    } else {
                                        Text("Free")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(.white)
                                        Image("free")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 18, height: 18)
                                    }
                                }
                                .frame(width: 80, height: 36)
                                .background(isLoadingRewardedAd ? Color.gray : Color.red)
                                .cornerRadius(8)
                            }
                            .disabled(isLoadingRewardedAd)
                        } else {
                            Text("Ready in\n   " + countdownText)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 80, height: 36)
                                .background(Color.gray.opacity(0.3))
                                .cornerRadius(8)
                                .monospacedDigit()
                        }
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)

                    if isLoadingProducts {
                        HStack {
                            Spacer()
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            Spacer()
                        }
                        .frame(height: 44)
                        .padding(.vertical, 8)
                    } else {
                        ForEach(purchaseOptions, id: \.product.id) { option in
                            coinPackRow(option: option)
                        }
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
            updateCountdown()
            if !canClaimFree {
                startTimer()
            }
            loadProducts()
        }
        .onDisappear {
            stopTimer()
        }
        .onChange(of: gameStateStore.gameState.lastFreeCoinDate) { _ in
            updateCountdown()
            if canClaimFree {
                stopTimer()
            } else {
                startTimer()
            }
        }
        .alert("Purchase", isPresented: $showPurchaseError) {
            Button("OK", role: .cancel) {
                purchaseError = nil
                showPurchaseError = false
            }
        } message: {
            if let message = purchaseError {
                Text(message)
            }
        }
        .alert("Ad", isPresented: $showRewardedAdError) {
            Button("OK", role: .cancel) {
                rewardedAdErrorMessage = nil
                showRewardedAdError = false
                isLoadingRewardedAd = false
            }
        } message: {
            if let message = rewardedAdErrorMessage {
                Text(message)
            }
        }
    }

    private func requestFreeCoinsAfterAd() {
        guard canClaimFree, !isLoadingRewardedAd else { return }
        isLoadingRewardedAd = true
        rewardedAdService.loadRewardedAd { loaded in
            guard loaded else {
                rewardedAdErrorMessage = "Ad is not available. Try again later."
                showRewardedAdError = true
                isLoadingRewardedAd = false
                return
            }
            rewardedAdService.showRewardedAd(
                onReward: {
                    gameStateStore.claimFreeCoins()
                    updateCountdown()
                    isLoadingRewardedAd = false
                },
                onFailure: { error in
                    rewardedAdErrorMessage = error?.localizedDescription ?? "Ad could not be shown."
                    showRewardedAdError = true
                    isLoadingRewardedAd = false
                }
            )
        }
    }

    private func coinPackRow(option: PurchaseOption) -> some View {
        let isPurchasing = purchasingProductId == option.product.id
        return HStack {
            HStack(spacing: 10) {
                Image("coin")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30, height: 30)
                Text("+ \(option.coins)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }

            Spacer()

            Button(action: {
                purchase(option)
            }) {
                Group {
                    if isPurchasing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.9)
                    } else {
                        Text(option.product.displayPrice)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                .frame(width: 80, height: 36)
                .background(isPurchasing ? Color.gray : Color.red)
                .cornerRadius(8)
            }
            .disabled(isPurchasing)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }

    private func loadProducts() {
        isLoadingProducts = true
        inAppPurchaseService.loadPurchaseOptions { result in
            switch result {
            case .success(let options):
                purchaseOptions = options
            case .failure:
                purchaseOptions = []
            }
            isLoadingProducts = false
        }
    }

    private func purchase(_ option: PurchaseOption) {
        purchasingProductId = option.product.id
        purchaseError = nil
        inAppPurchaseService.purchase(option) { result in
            purchasingProductId = nil
            switch result {
            case .success:
                break
            case .failure(let error):
                let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
                if message.lowercased().contains("cancel") {
                    return
                }
                purchaseError = message
                showPurchaseError = true
            }
        }
    }

    private func updateCountdown() {
        let remaining = gameStateStore.getFreeCoinCooldownRemaining()
        countdownSeconds = Int(remaining)
    }

    private func startTimer() {
        stopTimer()
        guard !canClaimFree else { return }

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            let remaining = gameStateStore.getFreeCoinCooldownRemaining()
            countdownSeconds = Int(remaining)

            if remaining <= 0 {
                self.stopTimer()
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func dismissAlert() {
        stopTimer()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            isPresented = false
        }
    }
}
