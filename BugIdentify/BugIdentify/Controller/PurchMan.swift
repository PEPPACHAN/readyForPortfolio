import StoreKit
import SwiftUI
import Foundation

@MainActor
final class PurchMan: ObservableObject {
    @AppStorage("pw") private var pw: Bool = true
    @AppStorage("isFirstPurchase") private var isFirstPurchase: Bool = true
    @AppStorage("isFirstLaunch") private var isFirstLaunch: Bool = true
    private let prodIds = ["com.yearAccessPrem", "com.weekAccessPrem"]
    @Published var prods: [Product] = []
    @Published var select: Product?
    private var upd: Task<Void, Never>? = nil
    private(set) var purchIds = Set<String>()
    
    var hasPro: Bool {
        print(!self.purchIds.isEmpty)
        return self.purchIds.isEmpty
    }
    
    init() {
        Task {
            await self.updates()
            self.upd = observeTransactionUpdates()
            do {
                try await loadProds()
            } catch {
                print("Cant load prods")
            }
            select = prods.first
        }
    }
    deinit {
        self.upd?.cancel()
    }
    
    private func loadProds() async throws {
        prods = try await Product.products(for: prodIds).sorted(by: { $0.price>$1.price })
    }
    
    func purchase() {
        Task {
            do {
                let res: Product.PurchaseResult? = try await select?.purchase()
                
                switch res {
                case .success(.verified(let trans)):
                    Task {
                        print("purch")
                        pw = false
                        isFirstLaunch = false
                        isFirstPurchase = false
                        await self.updates()
                        await trans.finish()
                    }
                case .success(.unverified(_, _)):
                    print("purch unverified")
                    break
                case .userCancelled:
                    print("user cancel")
                    break
                case .pending:
                    print("trans pending")
                    break
                case .none:
                    print("none")
                    break
                @unknown default:
                    print("unknown")
                    break
                }
            } catch {
                print("cant purch")
            }
            
        }
    }
    
    func updates() async {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else {
                continue
            }
            
            if transaction.revocationDate == nil {
                self.purchIds.insert(transaction.productID)
            } else {
                self.purchIds.remove(transaction.productID)
            }
        }
    }
    
    private func observeTransactionUpdates() -> Task<Void, Never> {
        Task(priority: .background) {
            for await verificationResult in Transaction.updates {
                await self.updates()
            }
        }
    }
    
    func rest() {
        Task {
            do {
                try await AppStore.sync()
            } catch {
                print("cant restore")
            }
        }
    }
    
}
