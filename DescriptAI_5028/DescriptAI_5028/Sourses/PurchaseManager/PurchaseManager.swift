






import Foundation
import StoreKit
import ApphudSDK


final class PurchaseManager: ObservableObject {
    private let targetPaywallIdentifier = "main"
    
    @Published private(set) var products: [ApphudProduct] = []
    @Published private(set) var currentActiveSubscriptions = Set<String>()
    @Published var chosenProduct: ApphudProduct?
    
    private var isInitialized = false
    
    var subscriptionIsActive: Bool {
        Apphud.hasActiveSubscription()
    }
    
    @MainActor
    func initializePaywallConfiguration() {
        Apphud.paywallsDidLoadCallback { [weak self] paywalls, error in
            guard let self = self else { return }
            
            if let errorMessage = error {
                print("Paywall loading error: \(errorMessage.localizedDescription)")
                return
            }
            
            guard let targetPaywall = paywalls.first(where: { $0.identifier == self.targetPaywallIdentifier }) else {
                return
            }
            
            Apphud.paywallShown(targetPaywall)
            self.products = targetPaywall.products
            self.chosenProduct = targetPaywall.products.last
            self.isInitialized = true
        }
    }
    
    @MainActor
    func processPurchase(completion: @escaping (Bool) -> Void) async {
        guard let productToPurchase = chosenProduct else {
            completion(false)
            return
        }
        
        Apphud.purchase(productToPurchase) { purchaseResult in
            if let purchaseError = purchaseResult.error {
                print("Purchase failed: \(purchaseError.localizedDescription)")
                completion(false)
                return
            }
            
            if let subscription = purchaseResult.subscription, subscription.isActive() {
                completion(true)
                return
            }
            
            if Apphud.hasActiveSubscription() {
                completion(true)
            } else {
                completion(false)
            }
        }
    }
    
    @MainActor
    func recoverPurchases(completion: @escaping (Bool) -> Void) {
        Apphud.restorePurchases { restoredSubscriptions, _, restorationError in
            if let restoreError = restorationError {
                print("Restore failed: \(restoreError.localizedDescription)")
                completion(false)
                return
            }
            
            if let firstSubscription = restoredSubscriptions?.first, firstSubscription.isActive() {
                completion(true)
                return
            }
            
            let hasValidSubscription = Apphud.hasActiveSubscription()
            completion(hasValidSubscription)
        }
    }
}
