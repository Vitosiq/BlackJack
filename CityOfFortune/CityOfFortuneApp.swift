import SwiftUI
import GoogleMobileAds

@main
struct CityOfFortuneApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var gameStateStore = GameStateStore()
    @StateObject private var gameCenterService = GameCenterService()
    @StateObject private var settingsStore = SettingsStore()
    private let rewardedAdService = RewardedAdService()
    private let musicService: MusicPlayerServiceProtocol = MusicPlayerService()

    init() {
        GADMobileAds.sharedInstance().start(completionHandler: nil)
    }

    var body: some Scene {
        WindowGroup {
            Group {
                switch appState.currentScreen {
                case .splash:
                    SplashView(appState: appState)
                case .main:
                    MainView(appState: appState, gameStateStore: gameStateStore, gameCenterService: gameCenterService, rewardedAdService: rewardedAdService, settingsStore: settingsStore, musicService: musicService)
                }
            }
            .onAppear {
                gameCenterService.authenticate { _ in }
            }
        }
    }
}
