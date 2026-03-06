







import StoreKit
import ApphudSDK
import Adapty

enum ProductType: String {
    case month_sub
    case year_sub
    case week_sub
    
    var title: String {
        switch self {
        case .month_sub:
            return NSLocalizedString("Monthly Plan", comment: "")
        case .year_sub:
            return NSLocalizedString("Yearly Plan", comment: "")
        case .week_sub:
            return NSLocalizedString("Weekly Plan", comment: "")
        }
    }
    
    var period: String {
        switch self {
        case .month_sub:
            return NSLocalizedString("/month", comment: "")
        case .year_sub:
            return NSLocalizedString("/year", comment: "")
        case .week_sub:
            return NSLocalizedString("/week", comment: "")
        }
    }
}

struct CustomProduct: Equatable {
    let prodID: String
    let prodTYPE: ProductType
    let priceDouble: Decimal
    let product: Product?
    let apphudProduct: ApphudProduct?
    
    func displayPrice() -> String {
        if let apphudProduct, let skProduct = apphudProduct.skProduct {
            return priceFormatter(locale: skProduct.priceLocale).string(from: skProduct.price) ?? "\(skProduct.price)"
        } else {
            return product?.displayPrice ?? ""
        }
    }
    
    private func priceFormatter(locale: Locale) -> NumberFormatter {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        return formatter
    }
    
    func weeklyPrice() -> String {
        var price: Double = 0.0
        switch prodTYPE {
        case .month_sub:
            price = priceDouble.doubleValue / 4
        case .year_sub:
            price = priceDouble.doubleValue / 52
        case .week_sub:
            price = priceDouble.doubleValue
        }
        
        if let priceLocale = apphudProduct?.skProduct?.priceLocale,
           let priceFormatted = priceFormatter(locale: priceLocale).string(from: price as NSNumber) {
            return "\(priceFormatted)"
        } else if let newPriceSymbol = product?.priceFormatStyle,
                  let priceFormatted = priceFormatter(locale: newPriceSymbol.locale).string(from: price as NSNumber) {
            return "\(priceFormatted)"
        } else {
            return "\(price)"
        }
    }
    
    func yearlyPrice() -> String {
        var price: Double = 0.0
        switch prodTYPE {
        case .month_sub:
            price = priceDouble.doubleValue * 12
        case .year_sub:
            price = priceDouble.doubleValue
        case .week_sub:
            price = priceDouble.doubleValue * 52
        }
        
        if let priceLocale = apphudProduct?.skProduct?.priceLocale,
           let priceFormatted = priceFormatter(locale: priceLocale).string(from: price as NSNumber) {
            return NSLocalizedString("Just", comment: "") + " " + "\(priceFormatted)" + " " + NSLocalizedString("per year", comment: "")
        } else if let newPriceSymbol = product?.priceFormatStyle,
                  let priceFormatted = priceFormatter(locale: newPriceSymbol.locale).string(from: price as NSNumber) {
            return NSLocalizedString("Just", comment: "") + " " + "\(priceFormatted)" + " " + NSLocalizedString("per year", comment: "")
        } else {
            return "\(price)"
        }
    }
} 

extension Decimal {
    var doubleValue:Double {
        return NSDecimalNumber(decimal:self).doubleValue
    }
}

public extension Product {
    
    var type: String? {
        
        var returnValue = ""
        switch self.subscription?.subscriptionPeriod.unit {
        case .day:
            returnValue = "WEEKLY"
        case .week:
            returnValue = "WEEKLY"
        case .month:
            returnValue = "MONTHLY"
        case .year:
            returnValue = "YEARLY"
        case nil:
            returnValue = ""
        }
        return returnValue
    }
    
    var calculateFactor:Double {
        
        var returnValue = 1.0
        switch self.subscription?.subscriptionPeriod.unit {
        case .day:
            returnValue = 1
        case .week:
            returnValue = 1
        case .month:
            returnValue = 4
        case .year:
            returnValue = 12
        case nil:
            returnValue = 1
        case .some(_):
            returnValue = 1
        }
        return returnValue
    }
    
    var title: String {
        var returnValue = ""
        switch self.subscription?.subscriptionPeriod.unit {
        case .day:
            returnValue = "Weekly plan"
        case .week:
            returnValue = "Weekly plan"
        case .month:
            returnValue = "Monthly plan"
        case .year:
            returnValue = "Yearly plan"
            
        case .none:
            returnValue = "Monthly plan"
        case .some(_):
            returnValue = "Monthly plan"
        }
        return returnValue
    }
    
    var period: String {
        var returnValue = ""
        switch self.subscription?.subscriptionPeriod.unit {
        case .day:
            returnValue = "/day"
        case .week:
            returnValue = "/week"
        case .month:
            returnValue = "/month"
        case .year:
            returnValue = "/year"
            
        case .none:
            returnValue = "/month"
        case .some(_):
            returnValue = "/month"
        }
        return returnValue
    }
    
    var periodLess: String {
        var returnValue = ""
        switch self.subscription?.subscriptionPeriod.unit {
        case .day:
            returnValue = "/day"
        case .week:
            returnValue = "/day"
        case .month:
            returnValue = "/week"
        case .year:
            returnValue = "/month"
            
        case .none:
            returnValue = "/month"
        case .some(_):
            returnValue = "/month"
        }
        return returnValue
    }
    
    private func priceFormatter(locale: Locale) -> NumberFormatter {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        return formatter
    }

    var rightPrice: String {
        var returnValue: NSNumber = 1.0
        switch self.subscription?.subscriptionPeriod.unit {
        case .day:
            returnValue = self.price /  7 as NSNumber
        case .week:
            returnValue = self.price /  7 as NSNumber
        case .month:
            returnValue = self.price /  4 as NSNumber
        case .year:
            returnValue = self.price / 12 as NSNumber
        case nil:
            returnValue = 1
        case .some:
            returnValue = 1
        }
        return("\(priceFormatter(locale: self.priceFormatStyle.locale).string(from: returnValue as NSNumber) ?? "0.0")")
    }
    
}

enum ProductTypeN: String {
    case weekly_premium_sub
    case yearly_premium_sub
    case monthly_premium_sub
    var title: String {
        return String(localized: String.LocalizationValue(stringLiteral: "-sub-Title-\(self.rawValue)"))
    }
    var period: String {
        return String(localized: String.LocalizationValue(stringLiteral: "-sub-Period-\(self.rawValue)"))
    }
    init(calculatedValue: String) {
        switch calculatedValue {
        case "WEEKLY":
            self = .weekly_premium_sub
        case  "YEARLY":
            self = .yearly_premium_sub
        default:
            
            self = .monthly_premium_sub
        }
    }
    
}
