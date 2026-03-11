import Foundation
import GameKit
import Combine

private let leaderboardID = "city_rating"
#warning("Change private let leaderboardID = city_rating to your actual leaderboard ID string from App Store Connect.")
/*Create the leaderboard in App Store Connect
 App Store Connect → your app → Game Center → Leaderboards → create a new leaderboard (e.g. “City rating”).
 Set the Leaderboard ID (e.g. city_rating or whatever you choose).
 Copy that ID.
 Use that ID in the app
 In CityOfFortune/Services/GameCenterService.swift, replace the placeholder:
 Change private let leaderboardID = "city_rating" to your actual leaderboard ID string from App Store Connect.
*/

final class GameCenterService: NSObject, ObservableObject, GameCenterServiceProtocol {
    private let leaderboardIDs = [leaderboardID]

    override init() {
        super.init()
    }

    func authenticate(completion: @escaping (Result<Void, Error>) -> Void) {
        let player = GKLocalPlayer.local
        if player.isAuthenticated {
            completion(.success(()))
            return
        }
        player.authenticateHandler = { [weak self] viewController, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            if viewController != nil {
                self?.presentAuthIfNeeded(viewController!)
            }
            completion(.success(()))
        }
    }

    func submitScore(_ score: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        guard GKLocalPlayer.local.isAuthenticated else {
            completion(.failure(GameCenterError.notAuthenticated))
            return
        }
        GKLeaderboard.submitScore(
            score,
            context: 0,
            player: GKLocalPlayer.local,
            leaderboardIDs: leaderboardIDs
        ) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }

    func loadLeaderboardEntries(completion: @escaping (Result<[LeaderboardEntryModel], Error>) -> Void) {
        guard GKLocalPlayer.local.isAuthenticated else {
            completion(.failure(GameCenterError.notAuthenticated))
            return
        }
        GKLeaderboard.loadLeaderboards(IDs: leaderboardIDs) { [weak self] boards, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            guard let board = boards?.first else {
                DispatchQueue.main.async { completion(.success([])) }
                return
            }
            let localPlayerID = GKLocalPlayer.local.gamePlayerID
            board.loadEntries(for: .global, timeScope: .allTime, range: NSRange(location: 1, length: 100)) { _, entries, _, error in
                if let error = error {
                    DispatchQueue.main.async { completion(.failure(error)) }
                    return
                }
                let models = (entries ?? []).map { entry in
                    LeaderboardEntryModel(
                        rank: entry.rank,
                        score: entry.score,
                        displayName: entry.player.displayName,
                        isLocalPlayer: entry.player.gamePlayerID == localPlayerID
                    )
                }
                DispatchQueue.main.async {
                    completion(.success(models))
                }
            }
        }
    }

    private func presentAuthIfNeeded(_ viewController: UIViewController) {
        DispatchQueue.main.async {
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let root = windowScene.windows.first?.rootViewController else { return }
            root.present(viewController, animated: true)
        }
    }
}

private enum GameCenterError: LocalizedError {
    case notAuthenticated
    var errorDescription: String? { "Game Center not authenticated." }
}
