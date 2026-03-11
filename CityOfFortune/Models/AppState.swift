import Foundation
import SwiftUI

enum AppScreen {
    case splash
    case main
}

@MainActor
class AppState: ObservableObject {
    @Published var currentScreen: AppScreen = .splash
    @Published var showOnboardingAlert: Bool = false {
        didSet {
            if !showOnboardingAlert {
                UserDefaults.standard.set(true, forKey: "hasShownOnboardingAlert")
            }
        }
    }
    @Published var showGameplayAlert: Bool = false {
        didSet {
            if !showGameplayAlert {
                UserDefaults.standard.set(true, forKey: "hasShownGameplayAlert")
            }
        }
    }
    
    init() {
        let hasShownAlert = UserDefaults.standard.bool(forKey: "hasShownOnboardingAlert")
        self.showOnboardingAlert = !hasShownAlert
        let hasShownGameplayAlert = UserDefaults.standard.bool(forKey: "hasShownGameplayAlert")
        self.showGameplayAlert = !hasShownGameplayAlert
        self.currentScreen = .splash
    }
    
    func completeSplash() {
        currentScreen = .main
    }
}

