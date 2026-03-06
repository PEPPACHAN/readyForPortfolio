






import Foundation
import StoreKit
import SwiftUI
import ApphudSDK

@MainActor
final class PurchaseManager: ObservableObject {
    
    static let shared = PurchaseManager()
    
    @Published var choice: ApphudProduct?
    
    @Published private(set) var products: [ApphudProduct] = []
    @Published private(set) var paywall: ApphudPaywall?
    @Published var hasPremium: Bool = false
    
    init() {
        checkPremium()
    }
    
    enum PaywallIds: String {
        case onboard = "onboard"
        case paywall = "paywall"
    }
    
    func loadProducts(paywall ids: PaywallIds) async throws {

        if let wall = await Apphud.paywall(ids.rawValue) {
            self.paywall = wall
            print(wall)
        }
        
        guard let paywall = paywall else { return }
        

        self.products = paywall.products.sorted {
            guard let price1 = $0.skProduct?.price, let price2 = $1.skProduct?.price else { return false }
            return price1.compare(price2) == .orderedAscending
        }
        print(products)
        if let prod = products.first {
            choice = prod
        }
        

        Apphud.paywallShown(paywall)
        print("Paywall \(paywall.identifier) was shawn")
    }
    
    func purchase() {
        guard let choice = choice else {
            print("No choice")
            return
        }
        
        Apphud.purchase(choice) { result in
           if let subscription = result.subscription, subscription.isActive() {
               print("Subscribtion succsesfully purchased")
               self.paywallClose()
           } else {
              print("Purchased failed")
           }
        }
        
    }
    
    func restore() {
        Apphud.restorePurchases { [weak self] _, _, _ in
            guard let self = self else { return }
            if Apphud.hasActiveSubscription() {
                self.paywallClose()
                print("restored")
            } else {
                hasPremium = false
                print("didnt resore")
            }
        }
    }
    
    func checkPremium() {
        hasPremium = Apphud.hasPremiumAccess()
    }
    
    func paywallClose() {
        guard let paywall = paywall else { return }
        Apphud.paywallClosed(paywall)
        products = []
        self.paywall = nil
        self.checkPremium()
    }
}

