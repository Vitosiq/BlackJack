import Foundation
import SwiftUI

struct AppSettings: Codable {
    var soundEnabled: Bool = true
    var musicEnabled: Bool = true
    var notificationsEnabled: Bool = true
    var vibrationEnabled: Bool = true
    
    static var `default`: AppSettings {
        AppSettings(
            soundEnabled: true,
            musicEnabled: true,
            notificationsEnabled: true,
            vibrationEnabled: true
        )
    }
}

@MainActor
class SettingsStore: ObservableObject {
    @Published var settings: AppSettings = .default {
        didSet {
            save()
        }
    }
    
    private let key = "savedSettings"
    
    init() {
        load()
    }
    
    private func save() {
        if let encoded = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }
    
    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) {
            settings = decoded
        } else {
            settings = .default
            save()
        }
    }
    
    func toggleSound() {
        settings.soundEnabled.toggle()
    }
    
    func toggleMusic() {
        settings.musicEnabled.toggle()
    }
    
    func toggleNotifications() {
        settings.notificationsEnabled.toggle()
    }
    
    func toggleVibration() {
        settings.vibrationEnabled.toggle()
    }
    
    func updateSound(_ enabled: Bool) {
        settings.soundEnabled = enabled
    }
    
    func updateMusic(_ enabled: Bool) {
        settings.musicEnabled = enabled
    }
    
    func updateNotifications(_ enabled: Bool) {
        settings.notificationsEnabled = enabled
    }
    
    func updateVibration(_ enabled: Bool) {
        settings.vibrationEnabled = enabled
    }
}
