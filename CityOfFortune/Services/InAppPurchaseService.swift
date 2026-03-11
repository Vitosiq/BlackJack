import Foundation
import StoreKit
import Combine


#warning("Create 6 consumable in-app purchases with these Product IDs (exactly):")
/*App Store Connect → your app → Features → In-App Purchases.
Create 6 consumable in-app purchases with these Product IDs (exactly):
city_fortune_coins_500
city_fortune_coins_800
city_fortune_coins_1500
city_fortune_coins_2500
city_fortune_coins_3500
city_fortune_coins_5000
For each product set price (e.g. 1.99, 2.99, 4.99, 6.99, 9.99, 12.99) and reference name / description as you like.
Agreements, tax, and banking must be complete for the app and for in-app purchases.
For sandbox testing: create a sandbox Apple ID in App Store Connect (Users and Access → Sandbox) and sign in with it on the device; then run the app and use the shop – purchases will use the sandbox and not real money.*/

private enum CoinProduct {
    static let ids = [
        "city_fortune_coins_500",
        "city_fortune_coins_800",
        "city_fortune_coins_1500",
        "city_fortune_coins_2500",
        "city_fortune_coins_3500",
        "city_fortune_coins_5000"
    ]

    static let coinsByProductId: [String: Int] = [
        "city_fortune_coins_500": 500,
        "city_fortune_coins_800": 800,
        "city_fortune_coins_1500": 1500,
        "city_fortune_coins_2500": 2500,
        "city_fortune_coins_3500": 3500,
        "city_fortune_coins_5000": 5000
    ]
}


final class InAppPurchaseService: ObservableObject, InAppPurchaseServiceProtocol {
    private let grantHandler: (String, Int) -> Void
    private var transactionObserver: Task<Void, Never>?

    init(grantHandler: @escaping (String, Int) -> Void) {
        self.grantHandler = grantHandler
        self.transactionObserver = Task { await observeTransactionUpdates() }
    }

    deinit {
        transactionObserver?.cancel()
    }

    func loadPurchaseOptions(completion: @escaping (Result<[PurchaseOption], Error>) -> Void) {
        Task {
            do {
                let products = try await Product.products(for: Set(CoinProduct.ids))
                let options: [PurchaseOption] = CoinProduct.ids.compactMap { id in
                    guard let product = products.first(where: { $0.id == id }),
                          let coins = CoinProduct.coinsByProductId[id] else { return nil }
                    return PurchaseOption(product: product, coins: coins)
                }
                await MainActor.run {
                    completion(.success(options))
                }
            } catch {
                await MainActor.run {
                    completion(.failure(error))
                }
            }
        }
    }

    func purchase(_ option: PurchaseOption, completion: @escaping (Result<Void, Error>) -> Void) {
        Task {
            do {
                let result = try await option.product.purchase()
                switch result {
                case .success(let verification):
                    switch verification {
                    case .verified(let transaction):
                        grantHandler(option.product.id, option.coins)
                        await transaction.finish()
                        await MainActor.run { completion(.success(())) }
                    case .unverified(_, let error):
                        await MainActor.run { completion(.failure(error)) }
                    }
                case .userCancelled:
                    await MainActor.run { completion(.failure(PurchaseError.userCancelled)) }
                case .pending:
                    await MainActor.run { completion(.failure(PurchaseError.pending)) }
                @unknown default:
                    await MainActor.run { completion(.failure(PurchaseError.unknown)) }
                }
            } catch {
                await MainActor.run { completion(.failure(error)) }
            }
        }
    }

    private func observeTransactionUpdates() async {
        for await result in Transaction.updates {
            guard case .verified(let transaction) = result else { continue }
            if let coins = CoinProduct.coinsByProductId[transaction.productID] {
                await MainActor.run {
                    grantHandler(transaction.productID, coins)
                }
            }
            await transaction.finish()
        }
    }
}

private enum PurchaseError: LocalizedError {
    case userCancelled
    case pending
    case unknown
    var errorDescription: String? {
        switch self {
        case .userCancelled: return "Purchase was cancelled."
        case .pending: return "Purchase is pending approval."
        case .unknown: return "An unknown error occurred."
        }
    }
}
