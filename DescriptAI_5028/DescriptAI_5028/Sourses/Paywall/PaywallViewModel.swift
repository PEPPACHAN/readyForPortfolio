






import Foundation
import ApphudSDK
import StoreKit

struct SubscriptionOption: Identifiable {
    let id = UUID()
    let title: String
    let price: String
    let weeklyPrice: String?
    let discountTag: String?
    var isSelected: Bool
}

final class PaywallViewModel: ObservableObject {
    let benefits: [String] = ["Edit transcript text", "Unlimited file processing", "Priority processing speed", "Advanced enhancement tools"]
    
    @Published var subscriptions: [SubscriptionOption] = [
        SubscriptionOption(title: "Weekly", price: "$2.56/week", weeklyPrice: nil, discountTag: nil, isSelected: false),
        SubscriptionOption(title: "Annual", price: "$39.99/year", weeklyPrice: "$0.77/week", discountTag: "Save 70%", isSelected: true)
    ]
    
    @Published var selectedIndex: Int = 1
    
    var selectedSubscription: SubscriptionOption? {
        subscriptions.first(where: { $0.isSelected })
    }
    
    func selectSubscription(_ subscription: SubscriptionOption) {
        subscriptions = subscriptions.map { option in
            var updated = option
            updated.isSelected = (option.id == subscription.id)
            return updated
        }
    }
    
    func selectSubscriptionByIndex(_ index: Int) {
        selectedIndex = index
        subscriptions = subscriptions.enumerated().map { i, option in
            var updated = option
            updated.isSelected = (i == index)
            return updated
        }
    }
    
    func getSubscriptionOption(for product: ApphudProduct, at index: Int) -> SubscriptionOption {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = product.skProduct?.priceLocale ?? Locale.current
        
        var price = formatter.string(from: product.skProduct?.price ?? 0) ?? "$0.00"
        let period = product.skProduct?.subscriptionPeriod
        
        var title = product.skProduct?.localizedTitle ?? "Subscription"
        var weeklyPrice: String? = nil
        var discountTag: String? = nil
        

        if let period = period {
            switch period.unit {
            case .week:
                title = "Weekly"
                price += "/week"
            case .month:
                title = "Monthly"
                price += "/month"

                if let priceValue = product.skProduct?.price.doubleValue {
                    let weeklyPriceValue = priceValue / 4.33
                    if let format = formatter.string(from: NSNumber(value: weeklyPriceValue)) {
                        weeklyPrice = format+"/week"
                    }
                }
            case .year:
                title = "Annual"
                price += "/year"

                if let priceValue = product.skProduct?.price.doubleValue {
                    let weeklyPriceValue = priceValue / 52.0
                    if let format = formatter.string(from: NSNumber(value: weeklyPriceValue)) {
                        weeklyPrice = format+"/week"
                    }
                }
                discountTag = "Save 70%"
            @unknown default:
                break
            }
        }
        
        return SubscriptionOption(
            title: title,
            price: price,
            weeklyPrice: weeklyPrice,
            discountTag: discountTag,
            isSelected: index == selectedIndex
        )
    }
}
