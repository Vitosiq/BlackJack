import Foundation
import UIKit
import GoogleMobileAds


final class RewardedAdService: NSObject, RewardedAdServiceProtocol {

#warning("Change adUnitID to your id because it is test id")
    private let adUnitID = "ca-app-pub-3940256099942544/1712485313"

    private var rewardedAd: GADRewardedAd?
    private var loadCompletion: ((Bool) -> Void)?
    private var rewardHandler: (() -> Void)?
    private var failureHandler: ((Error?) -> Void)?

    override init() {
        super.init()
    }

    func loadRewardedAd(completion: @escaping (Bool) -> Void) {
        DispatchQueue.main.async { [weak self] in
            self?.performLoad(completion: completion)
        }
    }

    private func performLoad(completion: @escaping (Bool) -> Void) {
        rewardedAd = nil
        let request = GADRequest()
        GADRewardedAd.load(withAdUnitID: adUnitID, request: request) { [weak self] ad, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("[RewardedAdService] Load failed: \(error.localizedDescription)")
                    self?.rewardedAd = nil
                    completion(false)
                    return
                }
                ad?.fullScreenContentDelegate = self
                self?.rewardedAd = ad
                completion(true)
            }
        }
    }

    func showRewardedAd(onReward: @escaping () -> Void, onFailure: ((Error?) -> Void)?) {
        DispatchQueue.main.async { [weak self] in
            self?.rewardHandler = onReward
            self?.failureHandler = onFailure
            self?.performShow()
        }
    }

    private func performShow() {
        guard let ad = rewardedAd else {
            failureHandler?(NSError(domain: "RewardedAdService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Ad not ready"]))
            failureHandler = nil
            rewardHandler = nil
            return
        }
        ad.present(fromRootViewController: nil, userDidEarnRewardHandler: { [weak self] in
            DispatchQueue.main.async {
                self?.rewardHandler?()
                self?.rewardHandler = nil
                self?.failureHandler = nil
            }
        })
    }
}

extension RewardedAdService: GADFullScreenContentDelegate {
    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        rewardedAd = nil
    }

    func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        rewardedAd = nil
        DispatchQueue.main.async { [weak self] in
            self?.failureHandler?(error)
            self?.failureHandler = nil
            self?.rewardHandler = nil
        }
    }
}
