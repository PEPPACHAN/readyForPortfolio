






import Foundation
import UIKit
import SwiftUI
import StoreKit
import ApphudSDK

extension String {
    
    static var lang: String = "en"
    
    func localizedPlural(_ count: Int) -> String {

        guard let path = Bundle.main.path(forResource: String.lang, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return "\(self) couldn't be found in Localizable.stringsdict for language \(String.lang)"
        }
        let formatString = NSLocalizedString(self, tableName: nil, bundle: bundle, value: self, comment: "\(self) couldn't be found in Localizable.stringsdict")
        return String.localizedStringWithFormat(formatString, count)
    }
    
    func changeLocale() -> String {
        guard let path = Bundle.main.path(forResource: String.lang, ofType: "lproj") else {
            print("localization path error")
            return ""
        }
        guard let bundle = Bundle(path: path) else {
            print("Failed to load bundle for \(String.lang)")
            return ""
        }
        
        return NSLocalizedString(self, tableName: nil, bundle: bundle, value: "", comment: "")
    }
    
    func capitalizeFirstLetter() -> String {

        guard let first = self.first else { return self }
        return first.uppercased() + self.dropFirst().lowercased()
    }
    
    func localizedDateString(from date: Date) -> String {
        let calendar = Calendar.current
        let day = calendar.component(.day, from: date)


        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMMM"
        monthFormatter.locale = Locale(identifier: "en_US")
        let englishMonth = monthFormatter.string(from: date)

        let localizedMonth = englishMonth.changeLocale()


        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"
        let timeString = timeFormatter.string(from: date)

        return "\(day) \(localizedMonth), \(timeString)"
    }
    
}

extension CGFloat {
    static var screen: CGRect {
        return UIScreen.main.bounds
    }
}

extension View {
    func roundedCorner(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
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
    func getPeriodString() -> String{
        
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
    
    func periodTitleLocalized() -> String {
        
        let localizedKey = "\(getPeriodString())"
        return localizedKey.changeLocale()
    }
    
    func periodsubTitleLocalized() -> String {
        
        let localizedKey = String.LocalizationValue(stringLiteral: "/\(getPeriodString())")
        return String(localized: localizedKey)
    }
}
