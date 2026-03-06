






import SwiftUI
import StoreKit


final class PurchaseManager: ObservableObject {
    static let shared = PurchaseManager()
    
    let productIds = ["com.weeklyAccess", "com.monthlyAccess", "com.yearlyAccess"]
    @AppStorage("paywall") private var isPaywall = false
    
    @Published private(set) var products: [Product] = []
    @Published private(set) var purchasedProductIDs = Set<String>()
    @Published var choice: Product?
    
    private var productsLoaded = false
    private var updates: Task<Void, Never>? = nil
    
    init() {
        Task {
            do {
                try await self.loadProducts()
                await self.updatePurchasedProducts()
            } catch {
                print("no products: \(error.localizedDescription)")
            }
        }
        self.updates = observeTransactionUpdates()
    }
    
    deinit {
        self.updates?.cancel()
    }
    
    var hasUnlockedPro: Bool {
        return !self.purchasedProductIDs.isEmpty
    }
    
    func loadProducts() async throws {
        guard !self.productsLoaded else { return }
        self.products = try await Product.products(for: productIds).sorted(by: { $0.price < $1.price })
        self.choice = self.products.first
        self.productsLoaded = true
    }
    
    func purchase(_ product: Product) async throws {
        let result = try await product.purchase()
        
        switch result {
        case let .success(.verified(transaction)):
            await transaction.finish()
            isPaywall = false
            await self.updatePurchasedProducts()
        case .success(.unverified(_, _)):
            break
        case .pending:
            break
        case .userCancelled:
            break
        @unknown default:
            break
        }
    }
    
    func restore() {
        Task {
            do {
                try await AppStore.sync()
            } catch {
                print(error.localizedDescription)
            }
        }
    }
    
    func updatePurchasedProducts() async {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else {
                continue
            }
            
            if transaction.revocationDate == nil {
                self.purchasedProductIDs.insert(transaction.productID)
            } else {
                self.purchasedProductIDs.remove(transaction.productID)
            }
        }
    }
    
    private func observeTransactionUpdates() -> Task<Void, Never> {
        Task(priority: .background) {
            for await verificationResult in Transaction.updates {
                do {
                    let transaction = try checkVerified(verificationResult)
                    print("Обновлена транзакция для продукта \(transaction.productID)")
                    
                    await transaction.finish()
                } catch {
                    print("Ошибка верификации транзакции: \(error)")
                }
                await self.updatePurchasedProducts()
            }
        }
    }
    
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let transaction):
            return transaction
        }
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
            )
        return Path(path.cgPath)
    }
}
