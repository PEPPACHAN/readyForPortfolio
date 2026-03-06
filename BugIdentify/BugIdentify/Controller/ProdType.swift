
import Foundation
import StoreKit

extension Decimal {
    var double:Double {
        return NSDecimalNumber(decimal:self).doubleValue
    }
}

public extension Product {
    var title: String {
        switch self.subscription?.subscriptionPeriod.unit {
        case .day:
            return "Dayly Access"
        case .week:
            return "Weekly Access"
        case .month:
            return "Monthly Access"
        case .year:
            return "Yearly Access"
        case .none:
            return "No Period"
        @unknown default:
            return "Unknown Period"
        }
    }
    
    var period: String {
        switch self.subscription?.subscriptionPeriod.unit {
        case .day:
            return "/day"
        case .week:
            return "/week"
        case .month:
            return "/month"
        case .year:
            return "/year"
        case .none:
            return "/none"
        @unknown default:
            return "/unknown"
        }
    }
    
    var per: String {
        switch self.subscription?.subscriptionPeriod.unit {
        case .day:
            return "per day"
        case .week:
            return "per week"
        case .month:
            return "per month"
        case .year:
            return "per year"
        case .none:
            return "per none"
        @unknown default:
            return "per unknown"
        }
    }
    
    enum Period {
        case day
        case week
        case month
        case year
    }
    
    func deli(of period: Period) -> Double {
        switch period {
        case .day:
            switch self.subscription?.subscriptionPeriod.unit {
            case .day:
                return self.price.double/1
            case .week:
                return self.price.double/7
            case .month:
                return self.price.double/30
            case .year:
                return self.price.double/365
            case nil:
                return 0.00
            case .some(_):
                return 0.00
            }
        case .week:
            switch self.subscription?.subscriptionPeriod.unit {
            case .day:
                return self.price.double/1
            case .week:
                return self.price.double/1
            case .month:
                return self.price.double/4
            case .year:
                return self.price.double/52
            case nil:
                return 0.00
            case .some(_):
                return 0.00
            }
        case .month:
            switch self.subscription?.subscriptionPeriod.unit {
            case .day:
                return self.price.double/1
            case .week:
                return self.price.double/1
            case .month:
                return self.price.double/1
            case .year:
                return self.price.double/12
            case nil:
                return 0.00
            case .some(_):
                return 0.00
            }
        case .year:
            switch self.subscription?.subscriptionPeriod.unit {
            case .day:
                return self.price.double/1
            case .week:
                return self.price.double/1
            case .month:
                return self.price.double/1
            case .year:
                return self.price.double/1
            case nil:
                return 0.00
            case .some(_):
                return 0.00
            }
        }
    }
    









}
