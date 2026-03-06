







import Foundation
import StoreKit
import Combine
import ApphudSDK

final class PurchaseManager: ObservableObject {
    private var subscriptionIDs: [String] = []
    private let paywallID = "main"
    
    @Published private(set) var availableSubscriptions: [ApphudProduct] = []
    @Published private(set) var activeSubscriptions = Set<String>()
    @Published var selectedSubscription: ApphudProduct?
    

    private var productsFetched = false
    















    
    var hasActiveSubscription: Bool {
        Apphud.hasActiveSubscription()
    }
    
    
    @MainActor func loadPaywalls() {
        Apphud.paywallsDidLoadCallback { pw, err in
            if let error = err {
                print(error.localizedDescription)
            }
            
            if let paywall = pw.first(where: { $0.identifier == self.paywallID}) {
                Apphud.paywallShown(paywall)
                self.availableSubscriptions = paywall.products.sorted { Float(truncating: $0.skProduct?.price ?? 0.0) < Float(truncating: $1.skProduct?.price ?? 0.0) }
                self.selectedSubscription = paywall.products.first
            }
            
        }
    }
    







    
    @MainActor func purchase(escaping: @escaping(Bool) -> Void ) async {
        guard let sub = selectedSubscription else { return }
        Apphud.purchase(sub) { result in
            if let error = result.error {
                debugPrint(error.localizedDescription)
                escaping(false)
            } else if let subs = result.subscription, subs.isActive() {
                escaping(true)
            } else {
                if Apphud.hasActiveSubscription() {
                    escaping(true)
                }
            }
        }
            














            
    }
    
    @MainActor func restorePurchases(escaping: @escaping(Bool)->Void) {
        Apphud.restorePurchases { subs, _, err in
            if let error = err {
                debugPrint(error.localizedDescription)
                escaping(false)
            }
            if subs?.first?.isActive() ?? false {
                escaping(true)
                return
            }
            
            if Apphud.hasActiveSubscription() {
                escaping(true)
            }
        }














    }
    






































}
