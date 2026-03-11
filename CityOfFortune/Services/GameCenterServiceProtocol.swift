import Foundation

struct LeaderboardEntryModel {
    let rank: Int
    let score: Int
    let displayName: String
    let isLocalPlayer: Bool
}

protocol GameCenterServiceProtocol: AnyObject {
    func authenticate(completion: @escaping (Result<Void, Error>) -> Void)

    func submitScore(_ score: Int, completion: @escaping (Result<Void, Error>) -> Void)

    func loadLeaderboardEntries(completion: @escaping (Result<[LeaderboardEntryModel], Error>) -> Void)
}
