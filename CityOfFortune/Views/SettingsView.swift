import SwiftUI
import StoreKit
import UserNotifications

struct SettingsView: View {
    @Binding var isPresented: Bool
    @ObservedObject var gameStateStore: GameStateStore
    @ObservedObject var settingsStore: SettingsStore
    @State private var showChangeName = false
    @State private var editedCityName = ""
    @State private var showResetAlert = false
    @State private var showSupport = false
    @ObservedObject var appState: AppState
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    dismissAlert()
                }
            
            VStack(spacing: 10) {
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

                VStack(alignment: .leading, spacing: 10) {
                    Text("Settings")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.bottom, 10)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("GENERAL")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                        
                        SettingRow(
                            title: "City Name",
                            subtitle: gameStateStore.gameState.cityName,
                            showToggle: false,
                            toggleValue: .constant(false),
                            action: {
                                editedCityName = gameStateStore.gameState.cityName
                                showChangeName = true
                            }
                        )
                        SettingRow(
                            title: "Notifications",
                            showToggle: false,
                            toggleValue: .constant(false),
                            action: {
                                NotificationManager.shared.checkPermission { status in
                                    DispatchQueue.main.async {
                                        switch status {
                                        case .notDetermined:
                                            NotificationManager.shared.requestPermission()

                                        case .denied, .authorized, .provisional, .ephemeral:
                                            openAppSettings()

                                        @unknown default:
                                            break
                                        }
                                    }
                                }
                            }
                        )
                        SettingRow(
                            title: "Share App",
                            showToggle: false,
                            toggleValue: .constant(false),
                            action: {
                                shareApp()
                            }
                        )
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("AUDIO")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .padding(.top, 10)
                        SettingRow(
                            title: "Music",
                            showToggle: true,
                            toggleValue: Binding(
                                get: { settingsStore.settings.musicEnabled },
                                set: { newValue in settingsStore.updateMusic(newValue) }
                            ),
                            action: nil
                        )
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("GAMEPLAY")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .padding(.top, 10)
                        
                        SettingRow(
                            title: "Tutorial",
                            showToggle: false,
                            toggleValue: .constant(false),
                            action: {
                                dismissAlert()

                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        appState.showOnboardingAlert = true
                                    }
                                }
                            }
                        )
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("LEGAL")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .padding(.top, 10)
                        
                        SettingRow(
                            title: "Privacy Policy",
                            showToggle: false,
                            toggleValue: .constant(false),
                            action: {
                                openURL("https://www.google.com")
                            }
                        )

                        SettingRow(
                            title: "Terms of Use",
                            showToggle: false,
                            toggleValue: .constant(false),
                            action: {
                                openURL("https://www.google.com")
                            }
                        )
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
            if showChangeName {
                ChangeNameVIew(
                    isPresented: $showChangeName,
                    cityName: $editedCityName,
                    onSave: { newName in
                        if !newName.isEmpty {
                            gameStateStore.updateCityName(newName)
                        }
                    }
                )
                .zIndex(2000)
                .transition(.opacity.combined(with: .scale))
            }
        }
        .transition(.opacity.combined(with: .scale))
        .alert("Reset Progress", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                gameStateStore.clearAllData()
            }
        } message: {
            Text("This will delete all your progress, balance, and city data. This action cannot be undone.")
        }
        .sheet(isPresented: $showSupport) {
            SupportView(isPresented: $showSupport)
        }
    }
    
    private func openAppSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
    
    private func dismissAlert() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            isPresented = false
        }
    }
    private func openURL(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        UIApplication.shared.open(url)
    }
    private func shareApp() {
        let text = "Check out this awesome app!"
        let url = URL(string: "https://apps.apple.com")!
        let items: [Any] = [text, url]

        let activityVC = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )

        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = scene.windows.first?.rootViewController {
            activityVC.popoverPresentationController?.sourceView = rootVC.view
            rootVC.present(activityVC, animated: true)
        }
    }
}

struct SettingRow: View {
    let title: String
    var subtitle: String? = nil
    let showToggle: Bool
    @Binding var toggleValue: Bool
    let action: (() -> Void)?
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.white)

            Spacer()

            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .padding(.trailing, 8)
            }

            if showToggle {
                Toggle("", isOn: $toggleValue)
                    .labelsHidden()
                    .toggleStyle(SwitchToggleStyle(tint: .green))
            } else if action != nil {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
            }
        }
        .frame(height: 50)
        .padding(.horizontal, 12)
        .background(Color.white.opacity(0.1))
        .cornerRadius(8)
        .contentShape(Rectangle())
        .onTapGesture {
            if !showToggle {
                action?()
            }
        }
    }
}

struct CityNameEditorView: View {
    @Binding var cityName: String
    @Binding var isPresented: Bool
    let onSave: (String) -> Void
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                TextField("City Name", text: $cityName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .font(.system(size: 16))
                    .padding()
                    .focused($isTextFieldFocused)
                
                Button(action: {
                    onSave(cityName)
                    isPresented = false
                }) {
                    Text("Save")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.green)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Edit City Name")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
            .onAppear {
                isTextFieldFocused = true
            }
        }
    }
}

struct LegalDocumentView: View {
    let title: String
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("\(title) Content")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                        .padding()
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        isPresented = false
                    }
                }
            }
        }
    }
}

struct SupportView: View {
    @Binding var isPresented: Bool
    @State private var supportText = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Contact Support")
                    .font(.system(size: 18, weight: .semibold))
                    .padding()
                
                TextEditor(text: $supportText)
                    .frame(height: 200)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.horizontal)
                
                Button(action: {
                    isPresented = false
                }) {
                    Text("Send")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.green)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Support")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        isPresented = false
                    }
                }
            }
        }
    }
}

final class NotificationManager {
    static let shared = NotificationManager()

    private init() {}

    func requestPermission(completion: @escaping (Bool) -> Void = { _ in }) {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
    }

    func checkPermission(completion: @escaping (UNAuthorizationStatus) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus)
            }
        }
    }
}
