import SwiftUI

struct RatingAlertView: View {
    @Binding var isPresented: Bool
    @ObservedObject var gameStateStore: GameStateStore
    var gameCenterService: GameCenterServiceProtocol

    @State private var entries: [LeaderboardEntryModel] = []
    @State private var isLoading = true
    @State private var errorMessage: String?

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
                    Text("Rating")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.bottom, 8)

                    if isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(1.2)
                            Spacer()
                        }
                        .frame(minHeight: 120)
                    } else if let message = errorMessage {
                        Text(message)
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(Array(entries.enumerated()), id: \.offset) { _, entry in
                                    ratingRow(
                                        rank: entry.rank,
                                        name: entry.isLocalPlayer ? gameStateStore.gameState.cityName : entry.displayName,
                                        score: entry.score,
                                        isLocalPlayer: entry.isLocalPlayer
                                    )
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .frame(maxHeight: 280)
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
            loadLeaderboard()
        }
    }

    private func ratingRow(rank: Int, name: String, score: Int, isLocalPlayer: Bool) -> some View {
        HStack {
            Text("\(rank)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.gray)
                .frame(width: 28, alignment: .leading)

            Text(name.isEmpty ? "—" : name)
                .font(.system(size: 15, weight: isLocalPlayer ? .semibold : .regular))
                .foregroundColor(isLocalPlayer ? .white : .white.opacity(0.9))
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer()

            Text("\(score)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(isLocalPlayer ? Color.white.opacity(0.2) : Color.white.opacity(0.1))
        .cornerRadius(8)
    }

    private func loadLeaderboard() {
        isLoading = true
        errorMessage = nil
        gameCenterService.submitScore(gameStateStore.gameState.rating) { _ in
        }
        gameCenterService.loadLeaderboardEntries { result in
            isLoading = false
            switch result {
            case .success(let list):
                entries = list.sorted { $0.rank < $1.rank }
                errorMessage = nil
            case .failure(let error):
                entries = []
                errorMessage = error.localizedDescription
            }
        }
    }

    private func dismissAlert() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            isPresented = false
        }
    }
}
