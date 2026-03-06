






import Foundation
import StoreKit

extension String {
    func localizedPlural(_ count: Int, lang: String) -> String {

        guard let path = Bundle.main.path(forResource: lang, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return "\(self) couldn't be found in Localizable.stringsdict for language \(lang)"
        }
        let formatString = NSLocalizedString(self, tableName: nil, bundle: bundle, value: self, comment: "\(self) couldn't be found in Localizable.stringsdict")
        return String.localizedStringWithFormat(formatString, count)
    }
    
    func changeLocale(lang: String) -> String {
        guard let path = Bundle.main.path(forResource: lang, ofType: "lproj") else {
            print("localization path error")
            return ""
        }
        guard let bundle = Bundle(path: path) else {
            print("Failed to load bundle for \(lang)")
            return ""
        }
        
        return NSLocalizedString(self, tableName: nil, bundle: bundle, value: "", comment: "")
    }
    
    func capitalizeFirstLetter() -> String {

        guard let first = self.first else { return self }
        return first.uppercased() + self.dropFirst().lowercased()
    }
}

public extension SKProduct {
    
    var localizedPrice: String? {
        return priceFormatter(locale: priceLocale).string(from: price)
    }
    
    private func priceFormatter(locale: Locale) -> NumberFormatter {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        return formatter
    }
}

public extension SKProductDiscount {
    

    var localizedPrice: String? {
        return priceFormatter(locale: priceLocale).string(from: price)
    }
    
    private func priceFormatter(locale: Locale) -> NumberFormatter {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        return formatter
    }
    


    var localizedSubscriptionPeriod: String {
        let dateComponents: DateComponents
        
        switch subscriptionPeriod.unit {
        case .day: dateComponents = DateComponents(day: subscriptionPeriod.numberOfUnits)
        case .week: dateComponents = DateComponents(weekOfMonth: subscriptionPeriod.numberOfUnits)
        case .month: dateComponents = DateComponents(month: subscriptionPeriod.numberOfUnits)
        case .year: dateComponents = DateComponents(year: subscriptionPeriod.numberOfUnits)
        @unknown default:
            print("WARNING: SwiftyStoreKit localizedSubscriptionPeriod does not handle all SKProduct.PeriodUnit cases.")

            dateComponents = DateComponents(month: subscriptionPeriod.numberOfUnits)
        }
        
        return DateComponentsFormatter.localizedString(from: dateComponents, unitsStyle: .full) ?? ""
    }
    
}

extension SKProduct.PeriodUnit {
    private func getPeriodString() -> String{
        
        let period: String = {
            switch self {
            case .day: return "Weeks"
            case .week: return "Weeks"
            case .month: return "Months"
            case .year: return "Years"
            default: return "undef"
            }
        }()
        return period
    }
    
    func periodTitleLocalized(lang: String) -> String {
        
        let localizedKey = "\(getPeriodString())"
        return localizedKey.changeLocale(lang: lang)
    }
    
    func periodsubTitleLocalized() -> String {
        
        let localizedKey = String.LocalizationValue(stringLiteral: "/\(getPeriodString())")
        return String(localized: localizedKey)
    }
}

