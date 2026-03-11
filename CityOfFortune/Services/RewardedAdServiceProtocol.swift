import Foundation

protocol RewardedAdServiceProtocol: AnyObject {
    func loadRewardedAd(completion: @escaping (Bool) -> Void)
    func showRewardedAd(onReward: @escaping () -> Void, onFailure: ((Error?) -> Void)?)
}
