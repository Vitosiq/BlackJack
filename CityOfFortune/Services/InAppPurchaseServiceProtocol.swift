import Foundation
import StoreKit
import Combine

struct PurchaseOption {
    let product: Product
    let coins: Int
}

protocol InAppPurchaseServiceProtocol: AnyObject, ObservableObject {
    func loadPurchaseOptions(completion: @escaping (Result<[PurchaseOption], Error>) -> Void)

    func purchase(_ option: PurchaseOption, completion: @escaping (Result<Void, Error>) -> Void)
}
